//
//  LMViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#define IPAD_IPHONE_UNIT_RATIO 2.4//32 vs 76.8

#import <QuartzCore/QuartzCore.h>

#import "LMOptions.h"
#import "LMButtonView.h"

#import "LMViewController.h"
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



@interface LMViewController () <InterpreterProtocol, UIAlertViewDelegate, LMButtonDelegate>

@property (strong, nonatomic) LMGame *game;

@property (weak, nonatomic) IBOutlet LMView *gridView;
@property (weak, nonatomic) IBOutlet LMView *unchangingView; //behind game view, draws constant, unchanging part of game
@property (weak, nonatomic) IBOutlet LMView *gameView;//draws changing parts
@property (weak, nonatomic) IBOutlet LMView *selectedGameView;//draws things that could change any frame. Includes beams when mirror is selected
@property (weak, nonatomic) IBOutlet LMView *highlightGameView;

@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet UILabel *typeLabel;

@property (nonatomic) BOOL showingInfo;
@property (nonatomic) BOOL moving;
@property (nonatomic) BOOL rotating;

@property (nonatomic) CGPoint firstTouch;

@property (nonatomic, strong) NSMutableSet *buttonsPressed;

@property (nonatomic, weak) UIAlertView *alert;//store so it isn't presented more than once

@property (nonatomic) double crosshairsRadius;

@property (nonatomic, strong) NSArray *changingObjects;

@property (nonatomic) BOOL challengeActive;

@property (nonatomic) LMObject <LMSelectableObject> *selectedObject;

@property (strong, nonatomic) NSMutableDictionary *pointListsForLazer;

@end

@implementation LMViewController

- (NSMutableDictionary *)pointListsForLazer {
    if (!_pointListsForLazer) {
        _pointListsForLazer=[NSMutableDictionary dictionary];
    }
    return _pointListsForLazer;
}

- (BOOL)grid {
    return [LMOptions grid];
}

- (BOOL)colorBlind {
    return YES;
}

- (void)setChallengeActive:(BOOL)challengeActive {
    _challengeActive=challengeActive;
    self.challengeButton.hidden=!challengeActive;
}

//takes an event and appends @" level %d", levelIndex
- (void)checkpoint:(NSString *)event {
#if BETA
    NSString *checkpoint = [NSString stringWithFormat:@"%@ level %d", event, self.game.level.levelIndex];
    [TestFlight passCheckpoint:checkpoint];
#endif
}

- (IBAction)goToMenu:(id)sender {
    if ([sender superview]) { //if pressed by button on screen, not programmatically called
        [self checkpoint:@"Quit"];
    }
    
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)resetChallenge {
    self.pointListsForLazer=nil;
    self.challengeActive = ![_game.challenge isEqualToString:CHALLENGE_NONE];
}

- (IBAction)reset:(id)sender {
    [self checkpoint:@"Reset"];
    [self reset];
}

#define FOGGINESS 0.25

- (void)loadLevel:(int)levelNumber type:(LMLevelType)type {
    self.game.level = [[LMLevel alloc] initWithLevel:levelNumber type:type];
    [self resetChallenge];
    [self checkpoint:@"Started"];
    self.view.backgroundColor=[UIColor blackColor];
}

#define WIN_MESSAGE @"Congratulations, you beat level %d."
#define CHALLENGE_MESSAGE @"Congratulations, you won and completed the challenge!"

- (void)checkChallengeActive {
    if ([self rightAngles]) {
        self.challengeActive=YES;
        for (LMLazer *lazer in self.game.lazers) {
            if (lazer.isOn) {
                self.challengeActive=self.challengeActive&&isRightAngle(lazer.angle);
            }
        }
        for (LMMirror *mirror in self.game.mirrors) {
            self.challengeActive=self.challengeActive&&isRightAngle(mirror.angle+M_PI/4);
        }
    }
}

#define PLAY_AGAIN_MESSAGE @"Play Again"
#define SELECT_LEVEL_MESSAGE @"Select Level"
#define NEXT_LEVEL_MESSAGE @"Next Level"

- (void)gameOver {
    //the user has won the game!
    if (!self.alert) { //don't put up more than one alert
        
        [self checkChallengeActive];
        
        NSString *message = [NSString stringWithFormat:WIN_MESSAGE, self.game.levelIndex];
        if (self.challengeActive) {
            message = CHALLENGE_MESSAGE;
        }
        NSString *nextLevel;
        if ((self.game.levelIndex<MAX_LEVEL && self.game.levelType==LMLevelFoggy)||(self.game.levelIndex<MAX_CLEAR_LEVEL && self.game.levelType==LMLevelClear)) {
            nextLevel=NEXT_LEVEL_MESSAGE;
        }
        
        [LMLevel completeLevel:self.game.levelIndex type:self.game.levelType challenge:self.challengeActive];
        
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"You Won!" message:message delegate:self cancelButtonTitle:nil otherButtonTitles:PLAY_AGAIN_MESSAGE, SELECT_LEVEL_MESSAGE, nextLevel, nil];
        self.alert=alert;
        [self.alert show];
    }
}

- (void)goToNextLevel {
    int currentLevel = self.game.levelIndex;
    LMLevelType currentType = self.game.levelType;
    self.game=nil;
    [self loadLevel:currentLevel+1 type:currentType];
    [self reset];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    //user has won
    [self checkpoint:@"Solved"];//put this here to ask question. Don't want to ask question when alertView is open.
    
    NSString *buttonPressed = [alertView buttonTitleAtIndex:buttonIndex];
    if ([buttonPressed isEqualToString:PLAY_AGAIN_MESSAGE]) {
        [self reset];
    } else if ([buttonPressed isEqualToString:SELECT_LEVEL_MESSAGE]) {
        [self goToMenu:nil];
    } else if ([buttonPressed isEqualToString:NEXT_LEVEL_MESSAGE]) {
        [self goToNextLevel];
    }
}

- (UIView *)instructionSuperview {
    return self.selectedGameView;
}

- (void)reset {
    self.pointListsForLazer=nil;
    self.changingObjects=nil;
    self.selectedObject=nil;
    for (id object in [self unchangingObjects]) {
        while ([object respondsToSelector:@selector(isActivated)] && [object isActivated]) {
            [object deactivate];
        }
    }
    [self.game resetGame];
    [self.gameView setNeedsDisplay];
    [self.unchangingView setNeedsDisplay];
    [self.instructionSuperview.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];//remove instructional views
    [self.instructionSuperview addSubview:[self instructionalView]];//put them back
    [self presentName];
    [self fadeName];
    [self.selectedGameView setNeedsDisplay];
    [self.highlightGameView setNeedsDisplay];
    [self resetChallenge];
    [self setObjectCenters];
    
    self.buttonsPressed=nil;
}

- (int)width {
    return 10;
}

- (int)height {
    return 12;
}


#define IPAD_BUTTON_LENGTH 50
#define BUTTON_LENGTH IPAD_BUTTON_LENGTH/IPAD_IPHONE_UNIT_RATIO//15

@synthesize unitHeight=_unitHeight, unitWidth=_unitWidth;

- (CGFloat)unitHeight {
    if (!_unitHeight) {
        _unitHeight = self.gameView.bounds.size.height/[self height];
        NSLog(@"unitheight:%g",_unitHeight);
    }
    return _unitHeight;
}

- (CGFloat)unitWidth {
    if (!_unitWidth) {
        _unitWidth=self.gameView.bounds.size.width/[self width];
        NSLog(@"unitwidth:%g",_unitWidth);
    }
    return _unitWidth;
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
    LMObject <LMSelectableObject> *object = self.selectedObject;
    if ([object respondsToSelector:@selector(setAngle:)]) {
        double oldAngle = object.angle;
        object.angle=object.angle+rotation.rotation;
        rotation.rotation-=(object.angle-oldAngle);//decreases rotation by amount angle increased.
        //this is because angle rounds to one of the 4 cardinal directions if close enough,
        //This way it's easy to get a rotation started again past a cardinal direction, but it's still easy to stop at a cardinal direction.
    }
    [self.gameView update];
}

#define MAX_DISTANCE_FROM_TOUCH 30
#define IPAD_MAX_DISTANCE_FROM_TOUCH 60

- (LMObject <LMSelectableObject> *)selectableObjectAtPoint:(CGPoint)point {
    LMObject <LMSelectableObject> *objectTapped;
    short maxDistance = (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())?IPAD_MAX_DISTANCE_FROM_TOUCH:MAX_DISTANCE_FROM_TOUCH;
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
/*
//works for center and corners
- (CGPoint)pointForOrientation:(LMOrientation)orientation atLocation:(LMLocation)location {
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    //center
    CGFloat x=unitWidth*(location.horizontalIndex+.5);
    CGFloat y=unitHeight*(location.verticalIndex+.5);
    CGFloat xDistToCorners = unitWidth*.5;
    CGFloat yDistToCorners = unitHeight*.5;
    if (orientation==OrientationTopLeft) {
        x-=xDistToCorners;
        y-=yDistToCorners;
    } else if (orientation==OrientationTopRight) {
        x+=xDistToCorners;
        y-=yDistToCorners;
    } else if (orientation==OrientationBottomLeft) {
        x-=xDistToCorners;
        y+=yDistToCorners;
    } else if (orientation==OrientationBottomRight) {
        x+=xDistToCorners;
        y+=yDistToCorners;
    }
    return CGPointMake(x, y);
}
*/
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
    [self.gameView update];
    [self.selectedGameView update];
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

- (IBAction)panOnGameView:(UIPanGestureRecognizer *)pan {
    
    if ([self gameIsOver]) {
        return;
    }
    
    //started
    if (pan.state==UIGestureRecognizerStateBegan) {
        //find object at start of pan
        LMLocation startLocation = [self locationOfPoint:self.firstTouch];
        LMObject <LMSelectableObject> *objectAtPoint = [self selectableObjectAtPoint:self.firstTouch];
        
        double distanceToSelected = CGPointDistance(self.firstTouch, [self centerOfObject:self.selectedObject]);
        double crosshairsRadius = self.crosshairsRadius*1.3;
        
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
            CGPoint currentPoint = [self translateToScreenUnits:self.selectedObject.centerPoint];
            CGPoint newPoint = CGPointMake(currentPoint.x+translation.x, currentPoint.y+translation.y);
            self.selectedObject.centerPoint=[self translateToModelUnits:newPoint];
            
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
            if ([LMOptions halfRotating]) {
                angleDifference/=2;
            }
            
            
            double angleBeforeRotate = self.selectedObject.angle;
            self.selectedObject.angle+=angleDifference;
            if (angleBeforeRotate!=self.selectedObject.angle) {//changed angle
                self.firstTouch=end;
            }
            self.crosshairsRadius=CGPointDistance(centerOfSelectedObject, end); //crosshairs should be at point touched
        }
        
    //done. this might not get called before the end of the game
    } else if (pan.state==UIGestureRecognizerStateEnded) {
        if (self.moving) {
            //if grid, snap to grid
            if ([self grid]) {
                self.selectedObject.location = [self locationOfPoint:[self translateToScreenUnits:self.selectedObject.centerPoint]];
                self.selectedObject.centerPoint = [self translateToModelUnits:[self centerOfObject:self.selectedObject calculateFromLocation:YES]];
            }
        } else if (self.rotating) {
            self.crosshairsRadius=0;//reset to default
        }
        //no more moving or rotating
        self.moving=NO;
        self.rotating=NO;
    }
    //reset translation
    [pan setTranslation:CGPointZero inView:pan.view];
    //update the view
    [self selectedObjectHasMovedOrRotated];
    
    if ([self.game.challenge isEqualToString:CHALLENGE_DONT_USE_MIRRORS]&&[self.selectedObject isKindOfClass:[LMMirror class]]) {
        self.challengeActive = NO;
    }
    if ([self.game.challenge isEqualToString:CHALLENGE_DONT_ROTATE_MIRRORS]&&[self.selectedObject isKindOfClass:[LMMirror class]]&&self.rotating) {
        self.challengeActive = NO;
    }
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
    if (self.challengeActive && [self.game.challenge isEqualToString:CHALLENGE_DONT_CROSS_BEAMS] && [self beamsOverlap]) {
        self.challengeActive=NO;
    }
    [self.selectedGameView update];
    [self.highlightGameView update];
}

- (LMGame *)game {
    if (!_game) {
        _game=[[LMGame alloc] init];
    }
    return _game;
}

- (LMView *)gameView {
    if (!_gameView) {
        LMView *gameView = [[LMView alloc] initWithFrame:self.view.bounds];
        gameView.interpreter=self;
        gameView.backgroundColor=[UIColor clearColor];
        [self.view addSubview:gameView];
        _gameView=gameView;
    }
    return _gameView;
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
}

- (void)fadeName {
    [UIView animateWithDuration:1 delay:.5 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.nameView.alpha=0;
    } completion:^(BOOL c){
        [self.nameView removeFromSuperview];
    }];
}

- (void)viewDidAppear:(BOOL)animated {
    [self hideInfoViewAnimated:NO];//doesn't work in willappear, called too often in didlayoutsubviews
    [self fadeName];
    [UIApplication sharedApplication].statusBarHidden=YES;
    if ([self respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) {
        // iOS 7
        [self performSelector:@selector(setNeedsStatusBarAppearanceUpdate)];
    }
    [super viewDidAppear:animated];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)viewDidDisappear:(BOOL)animated {
    [UIApplication sharedApplication].statusBarHidden=NO;
    [super viewDidDisappear:animated];
}

- (void)presentName {
    self.nameView=nil;
    [self nameView];//creates the nameview and puts it on screen
}

- (void)viewWillAppear:(BOOL)animated {
    [self presentName];
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [super viewWillDisappear:animated];
}

- (UIView *)nameView {
    if (!_nameView) {
        NSString *name = [self.game.level name];
        UITextView *nameView = [[UITextView alloc] initWithFrame:CGRectMake(0, 0, 300, 40)];
        nameView.center=self.gameView.center;
        [self.view addSubview:nameView];
        nameView.text=name;
        nameView.font=[UIFont fontWithName:LAZER_MAZE_FONT size:20];
        nameView.textAlignment=NSTextAlignmentCenter;
        nameView.userInteractionEnabled=NO;
        
        [[nameView layer] setBorderColor:[[UIColor whiteColor] CGColor]];
        [[nameView layer] setBorderWidth:2.3];
        [[nameView layer] setCornerRadius:15];
        [nameView setClipsToBounds:YES];
        _nameView=nameView;
    }
    return _nameView;
}

- (UIView *)instructionalView {
    UITextView *view;
    NSString * instruction = [self.game.level instruction];
    if (instruction) {
        view = [[UITextView alloc] initWithFrame:[self.game.level rectForInstruction]];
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

- (void)setUpGameViews {
    CGFloat totalWidth = self.view.bounds.size.width;
    CGFloat totalHeight = self.view.bounds.size.height;
    double ratioHeightToWidth = ((double)[self height])/[self width];//height/width
    CGFloat gameViewHeight = totalWidth*ratioHeightToWidth;
    CGRect gameViewFrame = CGRectMake(0, totalHeight-gameViewHeight, totalWidth, gameViewHeight);
    
    self.gameView.frame=gameViewFrame;
    self.gameView.interpreter=self;
    self.gameView.type=DisplayChanging;
    
    
    LMView *unchanging = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayUnchanging interpreter:self];
    [self.view insertSubview:unchanging belowSubview:self.gameView];
    self.unchangingView=unchanging;
    //unchanging.hidden=YES;
    
    //highlights go under walls
    LMView *highlighted = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayHighlights interpreter:self];
    [self.view insertSubview:highlighted belowSubview:self.unchangingView];
    highlighted.alpha=.5;
    self.highlightGameView=highlighted;
    self.highlightGameView.backgroundColor=[UIColor blackColor];
    if (self.game.levelType==LMLevelFoggy) {
        self.highlightGameView.backgroundColor=[UIColor colorWithWhite:FOGGINESS alpha:1];
    }
    //highlighted.hidden=YES;
    
    if ([self grid]) {
        LMView *gridView = [[LMView alloc] initWithFrame:gameViewFrame type:DisplayGrid interpreter:self];
        [self.view insertSubview:gridView belowSubview:self.highlightGameView];
        self.gridView=gridView;
    }
    
    LMView *selected = [[LMView alloc] initWithFrame:gameViewFrame type:DisplaySelected interpreter:self];
    [self.view insertSubview:selected aboveSubview:self.gameView];
    self.selectedGameView=selected;
    //selected.hidden=YES;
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

#define RUN_LOOP_WAIT 0.02

- (void)viewDidLoad
{
    CGSize menuSize = CGSizeMake(80, 35);
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 10, menuSize.width, menuSize.height)];
    menu.text=@"Menu";
    menu.delegate=self;
    [self.view insertSubview:menu belowSubview:self.infoView];
    
    CGSize resetSize = menuSize;
    LMButtonView *reset = [[LMButtonView alloc] initWithFrame:CGRectMake(20+resetSize.width, 10, resetSize.width, resetSize.height)];
    reset.text=@"Reset";
    reset.delegate=self;
    [self.view insertSubview:reset belowSubview:self.infoView];
    
    LMButtonView *challenge = [[LMButtonView alloc] initWithFrame:CGRectMake(30+menuSize.width+resetSize.width, 10, self.view.bounds.size.width-(40+menuSize.width+resetSize.width), menuSize.height)];
    challenge.text=@"Challenge";
    challenge.delegate=self;
    [self.view insertSubview:challenge belowSubview:self.infoView];
    self.challengeButton=challenge;
    
    [self setUpGameViews];
    
    CGFloat totalWidth = self.view.bounds.size.width;
    CGFloat totalHeight = self.view.bounds.size.height;
    double ratioHeightToWidth = ((double)[self height])/[self width];//height/width
    CGFloat gameViewHeight = totalWidth*ratioHeightToWidth;
    
    self.challengeButton.hidden = !self.challengeActive;
    
    self.view.backgroundColor=[UIColor blackColor];
    self.gameView.backgroundColor=[UIColor clearColor];
    
    [self.instructionSuperview addSubview:[self instructionalView]];
    
    self.infoView.frame = CGRectMake(0, 0, totalWidth, totalHeight-gameViewHeight);
    
    self.infoView.backgroundColor=[UIColor blackColor];
    self.showingInfo=YES;//will hide
    self.typeLabel.text=[NSString string];
    
    [self.gameView update];
    [self.unchangingView update];
    [self.gridView update];
    [self.selectedGameView update];
    [self.highlightGameView update];
    
    [self setObjectCenters];
    
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter] addObserverForName:NOTIFICATION_UPDATE_CHANGING object:nil queue:[[NSOperationQueue alloc] init] usingBlock:^(NSNotification *note) {
        if (!self.gameIsOver) {
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.changingObjects=nil;
                [self.gameView setNeedsDisplay];
                [self.selectedGameView setNeedsDisplay];
            }];
        }
    }];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(goalWasActivated) name:GOAL_ACTIVATED_NOTIFICATION object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(destroyObject:) name:NOTIFICATION_MIRROR_OVERLOADED object:nil];
    
    NSLog(@"Unit size:%g", [self unitHeight]);
    
    [self performSelector:@selector(update) withObject:nil afterDelay:RUN_LOOP_WAIT];
}

- (void)update {
    [self.game update:RUN_LOOP_WAIT];
    self.changingObjects=nil;
    [self.gameView setNeedsDisplay];
    [self.selectedGameView setNeedsDisplay];
    [self performSelector:@selector(update) withObject:nil afterDelay:RUN_LOOP_WAIT];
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

- (UIColor *)colorForObject:(id)object {
    UIColor *color;
    if ([object respondsToSelector:@selector(color)]) {
        switch ([(LMObject *)object color]) {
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
    }
    return color;
}







#define IPAD_MIRROR_LENGTH 53.0
#define MIRROR_LENGTH IPAD_MIRROR_LENGTH/IPAD_IPHONE_UNIT_RATIO//26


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

- (void)destroyObject:(NSNotification *)note {
    LMObject *object = note.object;
    self.changingObjects=nil;
    [self.game destroyObject:object];
    
    if ([self.selectedObject respondsToSelector:@selector(setObjectTouched:)]) {
        [(LMLazer *)self.selectedObject setObjectTouched:nil];
        //[self setBeamForLazer:(LMLazer *)self.selectedObject];
    }
    
    [self.gameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
    [self.selectedGameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
}



#define GOAL_DELAY 0 //even though this is zero, it helps by running on the next run of the run loop

- (BOOL)allGoalsActivated {
    for (LMGoal *goal in self.game.goals) {
        if (!goal.isActivated) {
            return NO;
        }
    }
    return YES;
}

- (void)goalWasActivated {
    if ([self allGoalsActivated]) {//every goal is activated
        [self performSelector:@selector(gameOver) withObject:nil afterDelay:GOAL_DELAY];//finish drawing, etc.
    }
    [self.highlightGameView setNeedsDisplay];
}

#define LINE_WIDTH 2
    
- (CGPoint)multipliedPoint:(LMPoint *)pointLM {
    CGPoint point = pointLM.point;
    point.x*=[self unitWidth];
    point.y*=[self unitHeight];
    return point;
}

static BOOL isRightAngle(double angle) {
#define RIGHT_VARIANCE .01
    double cosine = ABS(cos(angle));
    return cosine<RIGHT_VARIANCE||(ABS(1-cosine)<RIGHT_VARIANCE);
}



#define YELLOW_POWER 8
#define BLUE_POWER 11
#define GREEN_POWER 9
#define ORANGE_POWER 7
#define RED_POWER 5

- (BOOL)rightAngles {
    return [self.game.challenge isEqualToString:CHALLENGE_RIGHT_ANGLES];
}

static CGPoint centerOfRect(CGRect rect) {
    return CGPointMake(rect.origin.x+rect.size.width/2, rect.origin.y+rect.size.height/2);
}

- (double)crosshairsRadius {
    if (!_crosshairsRadius||!self.selectedObject) { //if not initialized, at zero, or not on screen, set to default
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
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
    
    path.lineWidth=LINE_WIDTH;
    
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
    path.lineJoinStyle=kCGLineJoinBevel;
    path.lineCapStyle=kCGLineCapRound;
    return path;
}

#define BETA_ALWAYS_SHOW_BEAM 0

- (UIBezierPath *)highlightForObject:(LMObject *)object {
    UIBezierPath *path = [UIBezierPath bezierPath];
    @try {
        NSArray *points = [object highlightCorners];
        [path moveToPoint:[self multipliedPoint:points[0]]];
        for (LMPoint *pt in points) {
            [path addLineToPoint:[self multipliedPoint:pt]];
        }
    }
    @catch (NSException *exception) {
        
    }
    @try {
        CGFloat radius = [object highlightRadius];
        [path appendPath:[UIBezierPath bezierPathWithArcCenter:[self multipliedPoint:object.drawnCenter] radius:radius*self.unitHeight startAngle:0 endAngle:2*M_PI clockwise:YES]];
    }
    @catch (NSException *exception) {
        
    }
    return path;
}
    
- (UIBezierPath *)unmovingPathForObject:(LMObject *)object {
    //circles don't move
    UIBezierPath *path;
    @try {
        CGFloat radius = [object drawnRadius];
        path = [UIBezierPath bezierPathWithArcCenter:[self multipliedPoint:object.drawnCenter] radius:radius*self.unitHeight startAngle:0 endAngle:2*M_PI clockwise:YES];
    }
    @catch (NSException *exception) {
        
    }
    return path;
}

- (UIBezierPath *)pathForObject:(LMObject *)object {
    UIBezierPath *path = [UIBezierPath bezierPath];
    @try {
        NSArray *points = [object drawnCorners];
        [path moveToPoint:[self multipliedPoint:points[0]]];
        for (LMPoint *pt in points) {
            [path addLineToPoint:[self multipliedPoint:pt]];
        }
    }
    @catch (NSException *exception) {
        
    }
    return path;
}

- (NSArray *)gridPaths {
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    NSMutableSet *mutablePaths = [NSMutableSet set];
    for (int n=1; n<[self width]; n++) {
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:CGPointMake(n*unitWidth, 0)];
        [path addLineToPoint:CGPointMake(n*unitWidth, self.gameView.bounds.size.height)];
        [mutablePaths addObject:path];
    }
    for (int n=1; n<[self height]; n++) {
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:CGPointMake(0, n*unitHeight)];
        [path addLineToPoint:CGPointMake(self.gameView.bounds.size.width, n*unitHeight)];
        [mutablePaths addObject:path];
    }
    return [mutablePaths allObjects];
}

- (BOOL)gameIsOver {
    return !!self.alert;
}
    
- (UIBezierPath *)beamForLazer:(LMLazer *)lazer {
    NSArray *beamPoints = [lazer beamPointsWithObjects:self.game.allObjects gameType:self.game.levelType];
    UIBezierPath *path;
    if (beamPoints) {
        path = [UIBezierPath bezierPath];
        [path moveToPoint:[self multipliedPoint:beamPoints[0]]];
        for (LMPoint *pt in beamPoints) {
            [path addLineToPoint:[self multipliedPoint:pt]];
        }
    }
    return path;
}

- (NSArray *)strokedPathColorsForView:(LMView *)view {
    NSMutableArray *paths;
    NSMutableArray *colors;
    if (view.type==DisplaySelected && ([self.selectedObject isKindOfClass:[LMMirror class]]/* || [self.selectedObject isKindOfClass:[LMLazer class]]*/)) {//when mirror (or lazer, maybe) is selected, beams must be constantly changing
        paths = [NSMutableArray array];
        colors = [NSMutableArray array];
        for (LMLazer *lazer in self.game.lazers) {
            UIBezierPath *beam = [self beamForLazer:lazer];
            if (beam) {
                [paths addObject:beam];
                [colors addObject:[self colorForObject:lazer]];
            }
        }
    }
    if (view.type==DisplayGrid) {
        return [self gridPathColors];
    }
    return paths?@[[paths copy], [colors copy]]:nil;
}

- (UIBezierPath *)strokedPathForView:(LMView *)view index:(int)n {
    UIBezierPath *path;
    if (view.type==DisplaySelected) {
        id object = self.selectedObject;
        path = [self strokedPathForObject:self.selectedObject];
        if ([object isKindOfClass:[LMLazer class]]) {
            if ([object isOn]) {
                UIBezierPath *beam = [self beamForLazer:object];
                if (!path) {
                    path = beam;
                } else {
                    [path appendPath:beam];
                }
            } else {
                [object setPointList:nil];
            }
        }
    } else if (view.type==DisplayChanging && ![self.selectedObject isKindOfClass:[LMMirror class]]) {//lazer beams, only if mirror is not selected
        if (n<[self changingObjects].count) {
            id object = [self changingObjects][n];
            if ([object isKindOfClass:[LMLazer class]]) {
                if ([object isOn]) {
                    path = [self beamForLazer:object];
                }
            }
        }
    }
    
    return path;
}

- (NSArray *)pathColorsForView:(LMView *)view {
    switch (view.type) {
        case DisplayChanging:
            return [self changingPathColors];
            break;
            
        case DisplaySelected:
            return [self selectedPathColors];
            break;
            
        case DisplayGrid:
            return nil;//[self gridPathColors]; (stroke intead)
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

//grid paths
- (NSArray *)gridPathColors {
    NSArray *paths = [self gridPaths];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:paths.count];
    
    for (id path in paths) {
        [colors addObject:[UIColor darkGrayColor]];//dark gray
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

//array of two arrays, paths, and colors
- (NSArray *)unchangingPathColors {
    NSArray *objects = [self unchangingObjects];
    NSMutableArray *paths = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:objects.count];
    
    for (LMObject *object in objects) {
        UIBezierPath *path = [self pathForObject:object];
        UIColor *color = [self colorForObject:object];
        [paths addObject:path];
        [colors addObject:color];
    }
    
    NSArray *unmoving = [objects arrayByAddingObjectsFromArray:[self changingObjects]];
    for (LMObject *object in unmoving) {
        UIBezierPath *path = [self unmovingPathForObject:object];
        UIColor *color = [self colorForObject:object];
        if (path) {
            [paths addObject:path];
            [colors addObject:color];
        }
    }
    
    return @[[paths copy], [colors copy]];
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

- (NSString *)identifierForIndex:(int)index forView:(LMView *)view{//color blind string
    NSString *identifier;
    if ([LMOptions colorBlind]) {
        if (view.type==DisplayChanging) {
            if (index<[self.changingObjects count]) {
                LMObject *object = [self changingObjects][index];
                if (object.color%10==0) {
                    identifier = [NSString stringWithFormat:@"%d", object.color];
                }
            }
        } else if (view.type==DisplayUnchanging) {
            if (index<self.unchangingObjects.count) {
                LMObject *object = [self unchangingObjects][index];
                if (object.color%10==0) {
                    identifier = [NSString stringWithFormat:@"%d", object.color];
                }
            }
        }
    }
    return  identifier;
}

@end