//
//  LMViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <GameKit/GameKit.h>
#define IPAD_IPHONE_UNIT_RATIO 2.4//32 vs 76.8

#import <QuartzCore/QuartzCore.h>

#import "LMOptions.h"
#import "LMButtonView.h"

#import "LMViewController.h"
#import "LMHeaderLayout.h"
#import "LMGame.h"
#import "LMView.h"
#import "LMMirror.h"

#import "LMLevel.h"

#import "LMObject.h"

#import "LMGoal.h"
#import "LMLazer.h"
#import "LMMirror.h"
#import "LMWallSegment.h"
#import "LMButton.h"
#import "LMDoor.h"
#import "LMGameOverViewController.h"




@interface LMViewController () <InterpreterProtocol, LMButtonDelegate, LMGameOverPresenter>

@property (strong, nonatomic) LMGame *game;

@property (strong, nonatomic) IBOutlet LMView *unchangingView; //behind game view, draws constant, unchanging part of game
@property (strong, nonatomic) IBOutlet LMView *gameView;//draws changing parts
@property (strong, nonatomic) IBOutlet LMView *selectedGameView;//draws things that could change any frame. Includes beams when mirror is selected
@property (strong, nonatomic) IBOutlet LMView *highlightGameView;

@property (strong, nonatomic) IBOutlet UIView *infoView;
@property (strong, nonatomic) IBOutlet UILabel *typeLabel;
@property (weak, nonatomic) LMButtonView *menuButton;
@property (weak, nonatomic) LMButtonView *resetButton;

@property (nonatomic) BOOL showingInfo;
@property (nonatomic) BOOL moving;
@property (nonatomic) BOOL rotating;

@property BOOL gameOverPresented;

@property (nonatomic) CGPoint firstTouch;

@property (nonatomic) double crosshairsRadius;

@property (nonatomic, strong) NSArray *changingObjects;

@property (nonatomic) LMObject <LMSelectableObject> *selectedObject;

@end

@implementation LMViewController

static const CGFloat LMLevelTitleHeight = 40;

@synthesize nameView=_nameView;
- (void)setNameView:(UIView *)nameView {
    [_nameView removeFromSuperview];
    _nameView=nameView;
}

- (void)selectLevel {
    [self dismissViewControllerAnimated:NO completion:^{
        [self goToMenu:nil];
    }];
}

- (void)resetLevel {
    [self presentName];
    [self dismissViewControllerAnimated:YES completion:nil];
    [self reset];
    self.gameOverPresented=NO;
}

- (void)nextLevel {
    [self dismissViewControllerAnimated:YES completion:nil];
    [self goToNextLevel];
    self.gameOverPresented=NO;
}

#define CHALLENGE_FADE_DURATION .4

- (void)challengeChanged {
    BOOL challengeShouldBeHidden = !self.game.challengeActive;
    if (self.challengeButton.isHidden!=challengeShouldBeHidden) {
        if (challengeShouldBeHidden) {
            [UIView animateWithDuration:CHALLENGE_FADE_DURATION animations:^{
                self.challengeButton.alpha=0;
            } completion:^(BOOL finished) {
                self.challengeButton.hidden=YES;
                self.challengeButton.alpha=1;
            }];
        } else {
            self.challengeButton.hidden=NO;//unhide quickly
        }
    }
}

- (IBAction)goToMenu:(id)sender {
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [[NSNotificationCenter defaultCenter] removeObserver:self.game];
    [[NSNotificationCenter defaultCenter] removeObserver:self];//this is necessary to make sure running games do not trigger dead games' goalActivated:, which can cause a GameOver method to be called on a dead game view controller.
    //unfortunately, there is no viewDidUnload method anymore, so I put it here, because all reversions to the menu happen through here.
    
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)reset:(id)sender {
    [self reset];
}

#define FOGGINESS 0.25

- (void)loadLevel:(int)levelNumber type:(LMLevelType)type {
    self.game.level = [[LMLevel alloc] initWithLevel:levelNumber type:type];
    [self.game resetChallenge];
    self.view.backgroundColor=[UIColor blackColor];
}



- (void)goToNextLevel {
    int currentLevel = self.game.levelIndex;
    LMLevelType currentType = self.game.levelType;
    [[NSNotificationCenter defaultCenter] removeObserver:self.game];
    self.game=nil;
    [self loadLevel:currentLevel+1 type:currentType];
    [self reset];
}

- (UIView *)instructionSuperview {
    return self.selectedGameView;
}

- (void)reset {
    self.changingObjects=nil;
    self.selectedObject=nil;
    [self.game resetGame];
    [self.gameView setNeedsDisplay];
    [self.unchangingView setNeedsDisplay];
    [self.instructionSuperview.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];//remove instructional views
    UIView *instruction = [self instructionalView];
    if (instruction) [self.instructionSuperview addSubview:instruction];
    [self presentName];
    [self fadeName];
    [self.selectedGameView setNeedsDisplay];
    [self.highlightGameView setNeedsDisplay];
    [self.game resetChallenge];
    [self challengeChanged];
    [self setObjectCenters];
    [self turnThingsOn];//turn on red lazers
}

- (int)width {
    return 10;
}

- (int)height {
    return 12;
}

- (CGFloat)unitHeight {
    return self.gameView.bounds.size.height/[self height];
}

- (CGFloat)unitWidth {
    return self.gameView.bounds.size.width/[self width];
}

- (LMLocation)locationOfPoint:(CGPoint)point {
    LMLocation location;
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    location.horizontalIndex=point.x/unitWidth;
    location.verticalIndex=point.y/unitHeight;
    return location;
}

- (IBAction)displayChallenge:(id)sender {
    self.typeLabel.text = self.game.challenge;
    
    [self showInfoViewAnimated:YES];
}

- (IBAction)rotationGesture:(UIRotationGestureRecognizer *)rotation {
    [self.game changeAngleBy:rotation.rotation];
    rotation.rotation=0;
    [self.gameView update];
}

#define MAX_DISTANCE_FROM_TOUCH 30
#define IPAD_MAX_DISTANCE_FROM_TOUCH 60

- (LMObject <LMSelectableObject> *)selectableObjectAtPoint:(CGPoint)point {
    LMObject <LMSelectableObject> *objectTapped;
    short maxDistance = (UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom)?IPAD_MAX_DISTANCE_FROM_TOUCH:MAX_DISTANCE_FROM_TOUCH;
    double smallDistance = MAXFLOAT;//find object closest to tap
    
    for (LMObject <LMSelectableObject> *object in [self.game selectableObjects]) {
        CGPoint centerPoint = [self centerOfObject:object];
        CGFloat distance = CGPointDistance(point, centerPoint);
        if (distance<=maxDistance && distance<=smallDistance) {
            if (distance==smallDistance) {//there is another object at this location
                if ([object respondsToSelector:@selector(setCenterPoint:)]) {
                    //object can be dragged
                    //this new object is better than the old one, because it can be dragged away to free the old one for selectability.
                    objectTapped = object;
                }
            } else {
                objectTapped=object;
            }
            smallDistance=distance;
        }
    }
    return objectTapped;
}

- (IBAction)tapOnView:(UITapGestureRecognizer *)tap {
    UIView *instructionalView = [self.instructionSuperview.subviews lastObject];
    if (instructionalView && CGRectContainsPoint(instructionalView.bounds, [tap locationInView:instructionalView])) {
        [UIView animateWithDuration:1 animations:^{
            [instructionalView setAlpha:0];
        }completion:^(BOOL done){
            [instructionalView removeFromSuperview];
        }];
    } else {
        self.crosshairsRadius=0;
        UIView *view = tap.view;
        CGPoint point = [tap locationInView:view];
        self.selectedObject=[self selectableObjectAtPoint:point];
        [self hideInfoViewAnimated:YES];
        [self.gameView setNeedsDisplay];
    }
}

- (CGPoint)centerPointForObjectAtLocation:(LMLocation)location {
    return CGPointMake(self.unitWidth*(location.horizontalIndex+.5), self.unitHeight*(location.verticalIndex+.5));
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    CGPoint point = [[touches anyObject] locationInView:self.gameView];
    self.firstTouch=point;
    [super touchesBegan:touches withEvent:event];
}

- (void)setSelectedObject:(LMObject<LMSelectableObject> *)selectedObject {
    self.game.selectedObject=selectedObject;
    self.changingObjects=nil;
    if (![self.game gameComplete]) {
        [self.gameView update];
        [self.selectedGameView update];
    }
}

- (LMObject<LMSelectableObject> *)selectedObject {
    return self.game.selectedObject;
}
    
- (CGPoint)translateToModelUnits:(CGPoint)point {
    point.x/=self.unitHeight;
    point.y/=self.unitHeight;
    return point;
}
- (CGPoint)translateToScreenUnits:(CGPoint)point {
    point.x*=self.unitHeight;
    point.y*=self.unitHeight;
    return point;
}

#define DESELECT_DELAY .8

- (IBAction)panOnGameView:(UIPanGestureRecognizer *)pan {
    
    BOOL validPan = YES;
    //started
    if (pan.state==UIGestureRecognizerStateBegan) {
        //don't deselect in the middle
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(deselect:) object:self.game.selectedObject];
        
        //find object at start of pan
        LMLocation startLocation = [self locationOfPoint:self.firstTouch];
        LMObject <LMSelectableObject> *objectAtPoint = [self selectableObjectAtPoint:self.firstTouch];
        
        double distanceToSelected = CGPointDistance(self.firstTouch, [self centerOfObject:self.selectedObject]);
        double crosshairsRadius = self.crosshairsRadius*1.3;//radius of accepting touches
        
        BOOL moveTouched = [objectAtPoint respondsToSelector:@selector(setCenterPoint:)];
        BOOL rotateTouched = [objectAtPoint respondsToSelector:@selector(setAngle:)];
        BOOL rotateSelected = [self.selectedObject respondsToSelector:@selector(setAngle:)];
        if (distanceToSelected<crosshairsRadius && rotateSelected && objectAtPoint!=self.selectedObject) {//close enough that should probably rotate no matter what (unless object is selected)
            moveTouched=NO; rotateTouched=NO;
        }
        
        if (moveTouched) {//object can be moved
            self.moving=YES; //moving
            self.rotating=NO;
            self.selectedObject=objectAtPoint; //this object
            objectAtPoint.centerPoint=[self translateToModelUnits:[pan locationInView:self.gameView]]; //move to the center of the pan
            
        } else if (rotateTouched) {//object can be rotated
            self.moving=NO;
            self.rotating=YES;//rotating
            self.selectedObject=objectAtPoint; //this object
            //point object toward touch
            CGPoint touch = [self centerPointForObjectAtLocation:startLocation];
            touch.x+=cos(objectAtPoint.angle);
            touch.y+=sin(objectAtPoint.angle);
            self.firstTouch=touch;
        } else if (rotateSelected) { //drag to rotate the selected object
            self.moving=NO;
            self.rotating=YES; //rotate
        }
        
    //continuing drag
    } else if (pan.state==UIGestureRecognizerStateChanged) {
        
        if (self.moving) {
            CGPoint translation = [pan translationInView:pan.view];
            if (CGRectContainsPoint(pan.view.bounds, [pan locationInView:pan.view])) {
                CGPoint currentPoint = [self translateToScreenUnits:self.selectedObject.centerPoint];
                CGPoint newPoint = CGPointMake(currentPoint.x+translation.x, currentPoint.y+translation.y);
                [self.game changePointTo:[self translateToModelUnits:newPoint]];
            } else {
                validPan=NO;
            }
            
        } else if (self.rotating) {//rotate
            CGPoint start = self.firstTouch;
            CGPoint end = [pan locationInView:self.gameView];
            
            CGPoint centerOfSelectedObject = [self centerOfObject:self.selectedObject];
            
            double startAngle = angleFromPointToPoint(centerOfSelectedObject, start);
            double endAngle = angleFromPointToPoint(centerOfSelectedObject, end);
            while (startAngle-endAngle>3) {
                startAngle-=2*M_PI;
            }
            while (startAngle-endAngle<-3) {
                endAngle-=2*M_PI;
            }
            
            if (isnan(startAngle)||isnan(endAngle)) {//without this code, lazers could actually disappear
                return;
            }
            
            double angleDifference = endAngle-startAngle;
            
            double angleBeforeRotate = self.selectedObject.angle;
            if ([LMOptions quickRotate] && [self.selectedObject isKindOfClass:[LMLazer class]]) {
                [self.game changeAngleTo:endAngle];
            } else {
                [self.game changeAngleBy:angleDifference];
            }
            
            if (angleBeforeRotate!=self.selectedObject.angle) {//changed angle
                self.firstTouch=end;
            }
            self.crosshairsRadius=CGPointDistance(centerOfSelectedObject, end); //crosshairs should be at point touched
        }
        
    //done. this might not get called before the end of the game
    } else if (pan.state==UIGestureRecognizerStateEnded) {
        if (self.moving && !CGRectContainsPoint(pan.view.bounds, [pan locationInView:pan.view])) {
            validPan=NO;
        } else if (!self.moving && self.rotating) {
            self.crosshairsRadius=0;//reset to default
        }
        
        //if was rotating, deselect after a certain time. this is due to people's tendency to rotate and then want to drag one nearby. With moving of mirrors this is not a problem and it's common for someone to move a mirror, wait a bit, and then rotate the mirror
        if (self.rotating) {
            double delay = DESELECT_DELAY;
            if ([LMOptions quickRotate]) {
                delay=0;
            }
            [self performSelector:@selector(deselect:) withObject:self.game.selectedObject afterDelay:delay];
        }
        //no more moving or rotating
        self.moving=NO;
        self.rotating=NO;
    }
    if (validPan) {
        //reset translation
        [pan setTranslation:CGPointZero inView:pan.view];
        //update the view
        if (![self.game gameComplete]) {
            [self selectedObjectHasMovedOrRotated];
        }
    }
    
    if ([self.game.challenge isEqualToString:CHALLENGE_DONT_USE_MIRRORS]&&[self.selectedObject isKindOfClass:[LMMirror class]]) {
        self.game.challengeActive = NO;
    }
    if ([self.game.challenge isEqualToString:CHALLENGE_DONT_ROTATE_MIRRORS]&&[self.selectedObject isKindOfClass:[LMMirror class]]&&self.rotating) {
        self.game.challengeActive = NO;
    }
}

- (void)deselect:(LMObject <LMSelectableObject> *)obj {
    [self.game deselectObject:obj];
    self.changingObjects=nil;//ah hah! this is very important
    [self.game updateDueToChanges];
    [self.gameView update];
    [self.selectedGameView update];
    [self.highlightGameView update];
}

- (BOOL)beamsOverlap {
    for (LMLazer *lazer in self.game.lazers) {
        for (LMLazer *otherLazer in self.game.lazers) {
            if (lazer!=otherLazer) {
                BOOL beamsOverlap = [lazer beamOverlapsWith:(LMLazer *)otherLazer];
                if (beamsOverlap) {
                    return YES;
                }
            }
        }
    }
    return NO;
}

- (void)selectedObjectHasMovedOrRotated {
    if (![self.game gameComplete]) {
        if (self.game.challengeActive && [self.game.challenge isEqualToString:CHALLENGE_DONT_CROSS_BEAMS] && [self beamsOverlap]) {
            self.game.challengeActive=NO;
        }
        [self.game updateDueToChanges];
        [self.gameView update];
        [self.selectedGameView update];
        [self.highlightGameView update];
    }
}

- (LMGame *)game {
    if (!_game) {
        _game=[[LMGame alloc] init];
    }
    return _game;
}

#define INFO_SLIDE_DURATION .2

- (void)hideInfoViewAnimated:(BOOL)animated {
    if (self.showingInfo) {
        CGRect frame = self.infoView.frame;
        CGFloat height = frame.size.height;
        frame.origin.y-=height;
        void(^hide)(void) = ^(void) {
            self.infoView.frame=frame;
        };
        [UIView animateWithDuration:INFO_SLIDE_DURATION*animated animations:hide completion:^(BOOL finished) {
            self.infoView.hidden=YES;
        }];
    }
    
    self.showingInfo=NO;
}

- (void)showInfoViewAnimated:(BOOL)animated {
    if (!self.showingInfo) {
        self.infoView.hidden=NO;
        CGRect frame = self.infoView.frame;
        CGFloat height = frame.size.height;
        frame.origin.y+=height;
        void(^show)(void) = ^(void) {
            self.infoView.frame = frame;
        };
        [UIView animateWithDuration:INFO_SLIDE_DURATION*animated animations:show];
    }
    
    self.showingInfo=YES;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect safe = LMHeaderSafeFrame(self.view);
    CGFloat top = CGRectGetMinY(safe) + 10;
    CGFloat left = CGRectGetMinX(safe);
    CGFloat leading = LMHeaderLeading(self.view);
    self.menuButton.frame = CGRectMake(leading, top, 80, 35);
    self.resetButton.frame = CGRectMake(leading + 90, top, 80, 35);
    self.challengeButton.frame = CGRectMake(leading + 180, top, MAX(0, CGRectGetMaxX(safe) - leading - 190), 35);

    CGRect board = [self gameBoardFrameInRect:safe];
    if (!CGRectEqualToRect(board, self.gameView.frame)) {
        for (LMView *layer in @[self.gameView, self.unchangingView, self.highlightGameView, self.selectedGameView]) {
            layer.frame = board;
            [layer setNeedsDisplay];
        }
        self.changingObjects = nil;
    }
    [self layoutLevelOverlays];
    CGFloat infoHeight = MAX(0, CGRectGetMinY(board) - CGRectGetMinY(safe));
    self.infoView.frame = CGRectMake(left, CGRectGetMinY(safe) - (self.showingInfo ? 0 : infoHeight), CGRectGetWidth(safe), infoHeight);
}

- (void)fadeName {
    UIView *nameView = self.nameView;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [UIView animateWithDuration:1.5 animations:^{
            nameView.alpha=0;
        }];
    });
}

- (void)viewDidAppear:(BOOL)animated {
    [self hideInfoViewAnimated:NO];//doesn't work in willappear, called too often in didlayoutsubviews
    [self fadeName];
    [self turnThingsOn];
    [super viewDidAppear:animated];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)presentName {
    [_nameView removeFromSuperview];
    self.nameView=nil;
    [self nameView];//creates the nameview and puts it on screen
}

- (void)viewWillAppear:(BOOL)animated {
    if (![self.game gameComplete]) {
        [self presentName];
    }
    [self.game updateDueToChanges];
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (UIView *)nameView {
    if (!_nameView) {
        NSString *name = [self.game.level name];
        UILabel *nameView = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 300, LMLevelTitleHeight)];
        [self.view addSubview:nameView];
        nameView.text=name;
        nameView.font=[UIFont fontWithName:LAZER_MAZE_FONT size:20];
        nameView.textAlignment=NSTextAlignmentCenter;
        nameView.textColor=UIColor.blackColor;
        nameView.backgroundColor=UIColor.whiteColor;
        nameView.adjustsFontSizeToFitWidth=YES;
        nameView.userInteractionEnabled=NO;
        
        [[nameView layer] setBorderColor:[[UIColor whiteColor] CGColor]];
        [[nameView layer] setBorderWidth:2.3];
        [[nameView layer] setCornerRadius:15];
        [nameView setClipsToBounds:YES];
        _nameView=nameView;
        [self layoutLevelOverlays];
    }
    return _nameView;
}

- (void)layoutLevelOverlays {
    CGRect board = self.gameView.frame;
    CGFloat headerBottom = CGRectGetMaxY(self.menuButton.frame);
    CGFloat gap = CGRectGetMinY(board) - headerBottom;
    CGRect titleBounds = _nameView.bounds;
    titleBounds.size.width = MIN(300, CGRectGetWidth(self.view.safeAreaLayoutGuide.layoutFrame));
    _nameView.bounds = titleBounds;
    _nameView.center = CGPointMake(CGRectGetMidX(board), headerBottom + gap / 2);
    _nameView.hidden = gap < CGRectGetHeight(_nameView.bounds);
    UITextView *instruction = (UITextView *)self.instructionSuperview.subviews.lastObject;
    if (instruction) [self layoutInstructionalView:instruction];
}

- (void)layoutInstructionalView:(UITextView *)instruction {
    CGRect board = self.gameView.bounds;
    if (CGRectIsEmpty(board)) return;

    CGFloat referenceWidth = UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad ? 768 : 320;
    CGFloat scale = CGRectGetWidth(board) / referenceWidth;
    CGRect frame = CGRectApplyAffineTransform([self.game.level rectForInstruction], CGAffineTransformMakeScale(scale, scale));
    CGFloat width = MIN(CGRectGetWidth(frame), CGRectGetWidth(board));
    CGFloat textHeight = ceil([instruction sizeThatFits:CGSizeMake(width, CGFLOAT_MAX)].height);
    if (textHeight > CGRectGetHeight(board)) {
        width = CGRectGetWidth(board);
        textHeight = ceil([instruction sizeThatFits:CGSizeMake(width, CGFLOAT_MAX)].height);
    }
    CGFloat height = MAX(CGRectGetHeight(frame), textHeight);
    CGFloat x = MIN(CGRectGetMinX(frame), CGRectGetMaxX(board) - width);
    CGFloat y = MAX(CGRectGetMinY(board), MIN(CGRectGetMinY(frame), CGRectGetMaxY(board) - height));
    instruction.frame = CGRectMake(x, y, width, height);
}

- (UIView *)instructionalView {
    UITextView *view;
    NSString * instruction = [self.game.level instruction];
    if (instruction) {
        view = [[UITextView alloc] initWithFrame:CGRectZero];
        view.alpha=.7;
        view.text=instruction;
        view.textColor = [UIColor blackColor];
        view.textAlignment=NSTextAlignmentCenter;
        view.font = [UIFont fontWithName:LAZER_MAZE_FONT size:20];
        view.backgroundColor = [UIColor whiteColor];
        view.userInteractionEnabled=NO;
        
        [[view layer] setBorderColor:[[UIColor whiteColor] CGColor]];
        [[view layer] setBorderWidth:2.3];
        [[view layer] setCornerRadius:15];
        [view setClipsToBounds:YES];
        [self layoutInstructionalView:view];
    }
    return view;
}

- (void)setObjectCenters {
    for (LMObject *object in self.game.allObjects) {
        if ([object respondsToSelector:@selector(setCenterPoint:)]) {
            [(id)object setCenterPoint:[self translateToModelUnits:[self centerOfObject:object calculateFromLocation:YES]]];
        }
    }
}

- (CGRect)gameBoardFrameInRect:(CGRect)safe {
    CGFloat ratio = (CGFloat)[self height] / [self width];
    CGFloat width = MIN(CGRectGetWidth(safe), MAX(0, CGRectGetHeight(safe) - 55 - LMLevelTitleHeight) / ratio);
    CGFloat height = width * ratio;
    return CGRectMake(CGRectGetMidX(safe) - width / 2, CGRectGetMaxY(safe) - height, width, height);
}

- (void)setUpGameViews {
    CGRect gameViewFrame = [self gameBoardFrameInRect:self.view.bounds];
    
    LMView *gameView = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayChanging interpreter:self];
    self.gameView=gameView;
    gameView.backgroundColor=[UIColor clearColor];
    gameView.isAccessibilityElement = YES;
    gameView.accessibilityLabel = @"Game board";
    gameView.accessibilityIdentifier = @"game-board";
    [self.view addSubview:gameView];
    
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panOnGameView:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOnView:)];
    UIRotationGestureRecognizer *rotate = [[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(rotationGesture:)];
    [gameView addGestureRecognizer:pan];
    [gameView addGestureRecognizer:tap];
    [gameView addGestureRecognizer:rotate];
    gameView.userInteractionEnabled=YES;
    
    
    LMView *unchanging = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayUnchanging interpreter:self];
    [self.view insertSubview:unchanging belowSubview:self.gameView];
    self.unchangingView=unchanging;
    
    //highlights go under walls
    LMView *highlighted = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayHighlights interpreter:self];
    [self.view insertSubview:highlighted belowSubview:self.unchangingView];
    highlighted.alpha=.5;
    self.highlightGameView=highlighted;
    self.highlightGameView.backgroundColor=[UIColor blackColor];
    if (self.game.levelType==LMLevelFoggy) {
        self.highlightGameView.backgroundColor=[UIColor colorWithWhite:FOGGINESS alpha:1];
    }
    
    LMView *selected = [[LMView alloc] initWithFrame:gameViewFrame type:DisplaySelected interpreter:self];
    [self.view insertSubview:selected aboveSubview:self.gameView];
    selected.backgroundColor=[UIColor clearColor];
    self.selectedGameView=selected;
}

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self goToMenu:button];
    } else if ([button.text isEqualToString:@"Reset"]) {
        [self reset:button];
    } else if ([button.text isEqualToString:@"Challenge"]) {
        [self displayChallenge:button];
    }
}

#define RUN_LOOP_WAIT 0.008

- (void)viewDidLoad
{
    CGSize menuSize = CGSizeMake(80, 35);
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 10, menuSize.width, menuSize.height)];
    menu.text=@"Menu";
    menu.delegate=self;
    self.menuButton=menu;
    [self.view insertSubview:menu belowSubview:self.infoView];
    
    CGSize resetSize = menuSize;
    LMButtonView *reset = [[LMButtonView alloc] initWithFrame:CGRectMake(20+resetSize.width, 10, resetSize.width, resetSize.height)];
    reset.text=@"Reset";
    reset.delegate=self;
    self.resetButton=reset;
    [self.view insertSubview:reset belowSubview:self.infoView];
    
    LMButtonView *challenge = [[LMButtonView alloc] initWithFrame:CGRectMake(30+menuSize.width+resetSize.width, 10, self.view.bounds.size.width-(40+menuSize.width+resetSize.width), menuSize.height)];
    challenge.text=@"Challenge";
    challenge.delegate=self;
    [self.view insertSubview:challenge belowSubview:self.infoView];
    self.challengeButton=challenge;
    
    [self setUpGameViews];
    
    self.view.backgroundColor=[UIColor blackColor];
    self.gameView.backgroundColor=[UIColor clearColor];
    
    UIView *instruction = [self instructionalView];
    if (instruction) [self.instructionSuperview addSubview:instruction];
    
    self.infoView.backgroundColor=[UIColor blackColor];
    self.showingInfo=YES;//will hide
    self.typeLabel.text=[NSString string];
    
    [self.gameView update];
    [self.unchangingView update];
    [self.selectedGameView update];
    [self.highlightGameView update];
    
    [self setObjectCenters];
    
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter] addObserverForName:NOTIFICATION_UPDATE_CHANGING object:nil queue:[[NSOperationQueue alloc] init] usingBlock:^(NSNotification *note) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            if (![self.game gameComplete]) {
                [self.game updateDueToChanges];
            }
            self.changingObjects=nil;
            [self.gameView setNeedsDisplay];
            [self.selectedGameView setNeedsDisplay];
        }];
        
    }];
    
    [self challengeChanged];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(goalWasActivated) name:GOAL_ACTIVATED_NOTIFICATION object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(destroyObject:) name:NOTIFICATION_MIRROR_OVERLOADED object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(challengeChanged) name:NOTIFICATION_CHALLENGE_CHANGED object:nil];
    
    [self turnThingsOn];
    
    [self performSelector:@selector(update) withObject:nil afterDelay:RUN_LOOP_WAIT];
}

- (void)update {
    if (![self.game gameComplete]) {
        if ([self.game updateDoors:RUN_LOOP_WAIT]) {
            self.changingObjects=nil;
            [self.gameView setNeedsDisplay];
            [self.highlightGameView update];
            [self.selectedGameView setNeedsDisplay];
        }
    }
    
    [self performSelector:@selector(update) withObject:nil afterDelay:RUN_LOOP_WAIT];
}

//really hard on processor. only call this when necessary, for example to turn lazers on at the start of the level
- (void)turnThingsOn {
    for (int i=0; i<3; i++) {
        [self.game updateDueToChanges];
    }
    
    [self.gameView update];
    [self.selectedGameView update];
    [self.highlightGameView update];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}






#pragma mark - Interpreter

- (UIColor *)green {
    static UIColor *green;
    if (!green) {
        green=[UIColor colorWithRed:0 green:.5 blue:0 alpha:1];
    }
    return green;
}

- (UIColor *)colorForLMColor:(LMColor)lmcolor {
    UIColor *color;
    switch (lmcolor) {
        case ColorBlack:
        color=[UIColor blackColor];
        break;
        
        case ColorBlue:
        //color=[UIColor colorWithRed:.6 green:.6 blue:1 alpha:1];
        color = [UIColor blueColor];
        break;
        
        case ColorClear:
        color=[UIColor clearColor];
        break;
        
        case ColorDarkGray:
        color=[UIColor darkGrayColor];
        break;
        
        case ColorLightGray:
        color=[UIColor lightGrayColor];
        break;
        
        case ColorRed:
        color=[UIColor redColor];
        break;
        
        case ColorWhite:
        color=[UIColor whiteColor];
        break;
        
        case ColorYellow:
        color=[UIColor yellowColor];
        break;
        
        case ColorGreen:
        color=[self green];
        break;
        
        case ColorOrange:
        color = [UIColor orangeColor];
        break;
        
        default:
        NSLog(@"No Such Color");
        abort();
    }
    return color;
}

- (UIColor *)colorForObject:(id)object {
    UIColor *color;
    if ([object respondsToSelector:@selector(color)]) {
        color = [self colorForLMColor:[(LMObject *)object color]];
        if ([object respondsToSelector:@selector(presence)] && [(LMMirror *)object presence]<1) {
            CGFloat r;
            CGFloat g;
            CGFloat b;
            [color getRed:&r green:&g blue:&b alpha:NULL];
            color = [UIColor colorWithRed:r green:g blue:b alpha:[(LMMirror *)object presence]];
        }
    }
    return color;
}

//boolean calculate forces calculation
- (CGPoint)centerOfObject:(LMObject *)object calculateFromLocation:(BOOL)calculate {
    if ([object respondsToSelector:@selector(centerPoint)] && !calculate) {
        return [self translateToScreenUnits:[(id)object centerPoint]];
    }
    
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    CGPoint center = CGPointMake(unitWidth*(object.location.horizontalIndex+.5), unitHeight*(object.location.verticalIndex+.5));
    return center;
}

- (CGPoint)centerOfObject:(LMObject *)object {
    return [self centerOfObject:object calculateFromLocation:NO];
}

#pragma mark - Interpreter

#define MIN_PRESENCE .01 //when a mirror is being overloaded by something it's helping to power, its presence just gets really small as the lazer's superposition decreases. Really cool side effect, but the mirrors have to disappear eventually.
- (void)destroyObject:(NSNotification *)note {
    LMMirror *object = note.object;
    double presence = object.presence;
    if (presence<MIN_PRESENCE) {
        self.changingObjects=nil;
        [self.game destroyObject:object];
    }
    [NSObject cancelPreviousPerformRequestsWithTarget:self.game selector:@selector(updateDueToChanges) object:nil];
    [self.game performSelector:@selector(updateDueToChanges) withObject:nil afterDelay:0];
    [self.gameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
    [self.selectedGameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
}

#define GAME_OVER_DELAY 0 //even though this is zero, it helps by running on the next run of the run loop

- (void)achievementDone:(NSString *)identifier percent:(double)percent {
    if (!GKLocalPlayer.localPlayer.isAuthenticated) return;
    GKAchievement *achievement = [[GKAchievement alloc] initWithIdentifier:identifier];
    achievement.percentComplete = MIN(100, percent * 100);
    [GKAchievement reportAchievements:@[achievement] withCompletionHandler:nil];
}

- (void)gameOver {
    //the user has won the game!
    if (!self.gameOverPresented) {
        self.gameOverPresented=YES;
        [LMLevel completeLevel:self.game.levelIndex type:self.game.levelType challenge:self.game.challengeActive];
        [self achievementDone:@"16Foggy" percent:[LMLevel numberOfLevelsCompletedWithType:LMLevelFoggy]/16.];
        [self achievementDone:@"32Foggy" percent:[LMLevel numberOfLevelsCompletedWithType:LMLevelFoggy]/32.];
        [self performSegueWithIdentifier:@"gameover" sender:nil];
    }
}

- (UIImage *)screenShot
{
    CGRect board = self.gameView.frame;
    if (CGRectIsEmpty(board)) return nil;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:board.size];
    UIView *instruction = self.instructionSuperview.subviews.lastObject;
    BOOL wasHidden = instruction.hidden;
    instruction.hidden = YES;
    UIImage *image = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGContextTranslateCTM(context.CGContext, -CGRectGetMinX(board), -CGRectGetMinY(board));
        [self.view.layer renderInContext:context.CGContext];
    }];
    instruction.hidden = wasHidden;
    return image;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"gameover"]) {
        LMGameOverViewController *destination = segue.destinationViewController;
        destination.completedGameScreenshot=[self screenShot];
        destination.levelIndex=self.game.levelIndex;
        destination.challenge=self.game.challengeActive;
        destination.nextLevelExists=[self.game nextLevelExists];
        [destination setDelegate:self];
    }
}

- (void)goalWasActivated {
    if (!self.gameOverPresented && !self.game.calculating) {
        [self.selectedGameView setNeedsDisplay];
        [self.highlightGameView setNeedsDisplay];
        [self.gameView setNeedsDisplay];
        if ([self.game gameComplete]) {//every goal is activated
            [self performSelector:@selector(gameOver) withObject:nil afterDelay:.01];
        }
    }
}

#define LINE_WIDTH 3

- (CGPoint)screenLocation:(CGPoint)modelCoordinates {
    modelCoordinates.x*=[self unitWidth];
    modelCoordinates.y*=[self unitHeight];
    return modelCoordinates;
}
    
- (CGPoint)multipliedPoint:(LMPoint *)pointLM {
    return [self screenLocation:pointLM.point];
}



#define YELLOW_POWER 8
#define BLUE_POWER 11
#define GREEN_POWER 9
#define ORANGE_POWER 7
#define RED_POWER 5

static CGPoint centerOfRect(CGRect rect) {
    return CGPointMake(rect.origin.x+rect.size.width/2, rect.origin.y+rect.size.height/2);
}

- (double)crosshairsRadius {
    if (!_crosshairsRadius||!self.selectedObject) { //if not initialized, at zero, or not on screen, set to default
        if (UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom) {
            _crosshairsRadius = 40*2;
        } else {
            _crosshairsRadius = 20*2;
        }
    }
    return _crosshairsRadius;
}

- (UIBezierPath *)crosshairsAroundObject:(LMObject *)object { //centered around (0, 0)
    double radius = self.crosshairsRadius;
    double length = self.crosshairsRadius/4;
    UIBezierPath *path = [UIBezierPath bezierPathWithArcCenter:CGPointZero radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
    //crosshairs
    //left
    [path moveToPoint:CGPointMake(-1*radius, 0)];
    [path addLineToPoint:CGPointMake(-1*radius+length, 0)];
    
    //crosshair in line with (turned on) lazer should not interfere with beam
    if (!([object isKindOfClass:[LMLazer class]]&&[(LMLazer *)object isOn])) {
        //right
        [path moveToPoint:CGPointMake(radius, 0)];
        [path addLineToPoint:CGPointMake(radius-length, 0)];
    } else if (self.game.levelType==LMLevelClear) {
        [path moveToPoint:CGPointMake(radius+length, 0)];
        [path addLineToPoint:CGPointMake(radius-length, 0)];
    }
    
    //bottom
    [path moveToPoint:CGPointMake(0, radius)];
    [path addLineToPoint:CGPointMake(0, radius-length)];
    //top
    [path moveToPoint:CGPointMake(0, -1*radius)];
    [path addLineToPoint:CGPointMake(0, -1*radius+length)];
    
    return path;
}

- (UIBezierPath *)strokedPathForObject:(id)object {
    UIBezierPath *path;
    if ([object isEqual:self.selectedObject]) {
        path = [self crosshairsAroundObject:object];
        if ([object respondsToSelector:@selector(angle)]&&[object respondsToSelector:@selector(location)]) {
            CGAffineTransform transform = CGAffineTransformMakeRotation([(LMLazer *)object angle]);
            [path applyTransform:transform];
            CGPoint center = [self centerOfObject:object];
            transform = CGAffineTransformMakeTranslation(center.x, center.y);
            [path applyTransform:transform];
        }
    }
    path.lineWidth=LINE_WIDTH;
    path.lineJoinStyle=kCGLineJoinBevel;
    path.lineCapStyle=kCGLineCapRound;
    return path;
}

- (UIBezierPath *)highlightForObject:(LMObject *)object {
    UIBezierPath *path = [UIBezierPath bezierPath];
    NSArray *points = [object highlightCorners];
    if (points) {
        [path moveToPoint:[self multipliedPoint:points[0]]];
        for (LMPoint *pt in points) {
            [path addLineToPoint:[self multipliedPoint:pt]];
        }
    }
    CGFloat radius = [object highlightRadius];
    if (radius) [path appendPath:[UIBezierPath bezierPathWithArcCenter:[self multipliedPoint:object.drawnCenter] radius:radius*self.unitHeight startAngle:0 endAngle:2*M_PI clockwise:YES]];
    return path;
}
    
- (UIBezierPath *)unmovingPathForObject:(LMObject *)object {
    //circles don't move
    UIBezierPath *path;
    CGFloat radius = [object drawnRadius];
    if (radius) {
        path = [UIBezierPath bezierPathWithArcCenter:[self multipliedPoint:object.drawnCenter] radius:radius*self.unitHeight startAngle:0 endAngle:2*M_PI clockwise:YES];
    }
    
    return path;
}

- (UIBezierPath *)pathForObject:(LMObject *)object {
    UIBezierPath *path = [UIBezierPath bezierPath];
    NSArray *points = [object drawnCorners];
    if (!points) {
        return path;
    }
    [path moveToPoint:[self multipliedPoint:points[0]]];
    for (LMPoint *pt in points) {
        [path addLineToPoint:[self multipliedPoint:pt]];
    }
    return path;
}

#define DASH_SIZE 1.
#define DONT_SHOW_LAZERS 1

//returns a set of @[UIBezierPaths, UIColor] to stroke
- (NSSet *)beamsForLazer:(LMLazer *)lazer {
#if DONT_SHOW_LAZERS
    if (self.game.levelType==LMLevelClear) {
        return nil;//no lazer beams
    }
#endif
    NSSet *segments = lazer.beamSegments;
    NSMutableSet *paths = [NSMutableSet setWithCapacity:segments.count];
    for (LMBeamSegment *segment in segments) {
        //only use startPoint, endPoint, and superposition for drawing
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:[self screenLocation:segment.startPoint]];
        [path addLineToPoint:[self screenLocation:segment.endPoint]];
        if (segment.superposition<1) {
            //find fraction
            CGFloat fraction = DASH_SIZE/segment.superposition;
            CGFloat dash[] = {DASH_SIZE, fraction};
            [path setLineDash:dash count:2 phase:0];
        }
        path.lineWidth=LINE_WIDTH;
        [paths addObject:@[path,[self colorForLMColor:segment.color]]];
    }
    return [paths copy];
}
/*
- (NSArray *)strokedPathColorsForView:(LMView *)view {
    NSMutableArray *paths;
    NSMutableArray *colors;
    if (view.type==DisplaySelected && ([self.selectedObject isKindOfClass:[LMMirror class]] || [self.selectedObject isKindOfClass:[LMLazer class]])) {//when mirror (or lazer, maybe) is selected, beams must be constantly changing
        paths = [NSMutableArray array];
        colors = [NSMutableArray array];
        for (LMLazer *lazer in self.game.lazers) {
            NSSet *beams = [self beamsForLazer:lazer];
            for (NSArray *beam in beams) {
                [paths addObject:beam[0]];
                [colors addObject:beam[1]];
            }
        }
    }
    return paths?@[[paths copy], [colors copy]]:nil;
}*/

- (NSSet *)strokedPathColorsForView:(LMView *)view index:(int)n {
    NSMutableSet *paths = [NSMutableSet set];
    if (view.type==DisplaySelected) {
        id object = self.selectedObject;
        [paths addObject:@[[self strokedPathForObject:self.selectedObject],[self colorForObject:object]]];//crosshairs
        if ([object isKindOfClass:[LMLazer class]]) {
            NSSet *beams = [self beamsForLazer:object];
            [paths addObjectsFromArray:[beams allObjects]];
        }
    } else if (view.type==DisplayChanging) {//lazer beams
        if (n<[self changingObjects].count) {
            id object = [self changingObjects][n];
            if ([object isKindOfClass:[LMLazer class]]) {
                [paths addObjectsFromArray:[[self beamsForLazer:object] allObjects]];
            }
        }
    }
    
    return [paths copy];
}

- (NSArray *)pathColorsForView:(LMView *)view {
    switch (view.type) {
        case DisplayChanging:
            return [self changingPathColors];
            break;
            
        case DisplaySelected:
            return [self selectedPathColors];
            break;
            
        case DisplayUnchanging:
            return [self unchangingPathColors];
            break;
            
        case DisplayHighlights:
            return [self highlightPathColors];
            break;
            
        default:
            NSLog(@"Unknown display type");
            break;
    }
    return nil;
}

- (NSArray *)highlightPathColors {
    NSArray *objects = [self unchangingObjects];
    NSMutableArray *paths = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:objects.count];
    
    for (LMObject *object in objects) {
        if ([object respondsToSelector:@selector(isActivated)] && [(id)object isActivated]) {
            UIBezierPath *path = [self highlightForObject:object];
            UIColor *color = [self colorForObject:object];
            [paths addObject:path];
            [colors addObject:color];
        }
    }
    return @[[paths copy], [colors copy]];
}

//walls and goals and buttons are unchanging
- (NSArray *)unchangingObjects {
    static NSPredicate *unchangingFilter;
    if (!unchangingFilter) {
        unchangingFilter = [NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
            return [evaluatedObject isKindOfClass:[LMWallSegment class]]||[evaluatedObject isKindOfClass:[LMGoal class]]||[evaluatedObject isKindOfClass:[LMButton class]];
        }];
    }
    NSArray *objects = [[[self.game allObjects] array] filteredArrayUsingPredicate:unchangingFilter];
    return objects;
}

//lazers (and beams), mirrors are changing
- (NSArray *)changingObjects {
    if (!_changingObjects) {
        /*static */NSPredicate *changingFilter;
        if (!changingFilter) {
            changingFilter = [NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
                return ([evaluatedObject isKindOfClass:[LMLazer class]]||[evaluatedObject isKindOfClass:[LMMirror class]]||[evaluatedObject isKindOfClass:[LMDoor class]]) && ![evaluatedObject isEqual:self.selectedObject];
            }];
        }
        NSArray *objects = [[[self.game allObjects] array] filteredArrayUsingPredicate:changingFilter];
        _changingObjects = objects;
    }
    
    return _changingObjects;
}

//array of two arrays, paths, and colors
- (NSArray *)changingPathColors {
    NSArray *objects = [self changingObjects];
    NSMutableArray *paths = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:objects.count];
    
    for (LMObject *object in objects) {
        UIBezierPath *path = [self pathForObject:object];
        UIColor *color = [self colorForObject:object];
        [paths addObject:path];
        [colors addObject:color];
    }
    return @[[paths copy], [colors copy]];
}

#define WINDOW_WIDTH 2.
#define TINT_DASH_SIZE 5.
#define REFLECT_DASH_SIZE 1.

//array of three arrays, paths, colors, and stroke
- (NSArray *)unchangingPathColors {
    NSArray *objects = [self unchangingObjects];
    NSMutableArray *paths = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *strokes = [NSMutableArray arrayWithCapacity:objects.count];
    
    for (LMObject *object in objects) {
        UIBezierPath *path = [self pathForObject:object];
        UIColor *color = [self colorForObject:object];
        BOOL window = [object isKindOfClass:[LMWallSegment class]] && [(LMWallSegment *)object wallType]==LMWindow;
        BOOL tintedWindow = [object isKindOfClass:[LMWallSegment class]] && [(LMWallSegment *)object wallType]==LMTintedWindow;
        BOOL reflectiveWindow = [object isKindOfClass:[LMWallSegment class]] && [(LMWallSegment *)object wallType]==LMReflectiveWindow;
        if (window||tintedWindow||reflectiveWindow) {
            [path closePath];
            [path setLineWidth:WINDOW_WIDTH];
        }
        if (tintedWindow||reflectiveWindow) {
            double size = tintedWindow?TINT_DASH_SIZE:REFLECT_DASH_SIZE;
            CGFloat dash[2] = {size, size};
            [path setLineDash:dash count:2 phase:0];
        }
        [paths addObject:path];
        [colors addObject:color];
        [strokes addObject:@(window||tintedWindow||reflectiveWindow)];
    }
    
    NSArray *unmoving = [objects arrayByAddingObjectsFromArray:[self changingObjects]];
    for (LMObject *object in unmoving) {
        UIBezierPath *path = [self unmovingPathForObject:object];
        UIColor *color = [self colorForObject:object];
        if (path) {
            [paths addObject:path];
            [colors addObject:color];
            [strokes addObject:@(NO)];
        }
    }
    
    return @[[paths copy], [colors copy], [strokes copy]];
}

- (NSArray *)selectedPathColors {
    if (self.selectedObject) {
        LMObject *object = [self.game selectedObject];
        NSArray *paths = [NSArray arrayWithObject:[self pathForObject:object]];
        NSArray *colors = [NSArray arrayWithObject:[self colorForObject:object]];
        return @[paths, colors];
    }
    return nil;
}



#pragma mark - Selectable Object Delegate

- (LMColor)colorForColor:(UIColor *)color {
    if ([color isEqual:[UIColor blueColor]]) {
        return ColorBlue;
    } else if ([color isEqual:[UIColor yellowColor]]) {
        return ColorYellow;
    } else if ([color isEqual:[UIColor redColor]]) {
        return ColorRed;
    } else if ([color isEqual:[UIColor whiteColor]]) {
        return ColorWhite;
    } else if ([color isEqual:[UIColor orangeColor]]) {
        return ColorOrange;
    } else if ([color isEqual:[self green]]) {
        return ColorGreen;
    }
    abort();
}

- (NSString *)identifierForIndex:(int)index forView:(LMView *)view point:(CGPoint *)point {//color blind string
    NSString *identifier;
    if ([LMOptions colorBlind]) {
        if (view.type==DisplayChanging) {
            if (index<[self.changingObjects count]) {
                LMObject *object = [self changingObjects][index];
                if (object.color%10==0) {
                    identifier = [NSString stringWithFormat:@"%d", object.color];
                    if ([object respondsToSelector:@selector(drawnCenter)]) {
                        *point = [self multipliedPoint:[(id)object drawnCenter]];
                    }
                }
            }
        } else if (view.type==DisplayUnchanging) {
            if (index<self.unchangingObjects.count) {
                LMObject *object = [self unchangingObjects][index];
                if (object.color%10==0) {
                    identifier = [NSString stringWithFormat:@"%d", object.color];
                }
                if ([object respondsToSelector:@selector(drawnCenter)]) {
                    *point = [self multipliedPoint:[(id)object drawnCenter]];
                }
            }
        }
    }
    return  identifier;
}

@end