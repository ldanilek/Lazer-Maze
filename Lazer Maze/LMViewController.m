//
//  LMViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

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

typedef struct {
    CGPoint start;
    CGFloat angle;
} LMGBeamRay;

static LMGBeamRay beamRayMake(CGPoint start, CGFloat angle) {
    LMGBeamRay ray;
    ray.start=start;
    ray.angle=angle;
    return ray;
}

@interface LMPoint : NSObject

@property (nonatomic) CGPoint point;
+ (LMPoint *)point:(CGPoint)point;

@end

@implementation LMPoint

+ (LMPoint *)point:(CGPoint)point {
    LMPoint *lmPoint = [[LMPoint alloc] init];
    lmPoint.point=point;
    return lmPoint;
}

@end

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
        if ([object respondsToSelector:@selector(setActivated:)]) {
            [object setActivated:NO];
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

#define BUTTON_LENGTH 15
#define IPAD_BUTTON_LENGTH 30

#define GOAL_RADIUS 8
#define IPAD_GOAL_RADIUS 17

@synthesize unitHeight=_unitHeight, unitWidth=_unitWidth;

- (CGFloat)unitHeight {
    if (!_unitHeight) {
        _unitHeight = self.gameView.bounds.size.height/[self height];
    }
    return _unitHeight;
}

- (CGFloat)unitWidth {
    if (!_unitWidth) {
        _unitWidth=self.gameView.bounds.size.width/[self width];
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

- (CGPoint)centerPointForObjectAtLocation:(LMLocation)location {
    return [self pointForOrientation:OrientationCenter atLocation:location];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    CGPoint point = [[touches anyObject] locationInView:self.gameView];
    self.firstTouch=point;
    [super touchesBegan:touches withEvent:event];
}

static CGFloat CGPointDistance(CGPoint point1, CGPoint point2) {
    CGFloat(^squared)(CGFloat) = ^(CGFloat sqrt) {
        return sqrt*sqrt;
    };
    return sqrtf(squared(point1.x-point2.x)+squared(point1.y-point2.y));
}

static double angleFromPointToPoint(CGPoint point1, CGPoint point2) {
    double xChange = point2.x-point1.x;
    double yChange = point2.y-point1.y;
    double angle = atan(ABS(yChange/xChange));
    if (xChange<0) {
        if (yChange<0) {
            //third quadrant
            angle+=M_PI;
        } else {
            //second quadrant
            angle=M_PI-angle;
        }
    } else if (yChange<0) {
        //fourth quadrant
        angle=2*M_PI-angle;
    }
    return angle;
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
            objectAtPoint.centerPoint=[pan locationInView:self.gameView]; //move to the center of the pan
            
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
            CGPoint currentPoint = self.selectedObject.centerPoint;
            CGPoint newPoint = CGPointMake(currentPoint.x+translation.x, currentPoint.y+translation.y);
            self.selectedObject.centerPoint=newPoint;
            
        } else if (self.rotating) {//rotate
            CGPoint start = self.firstTouch;
            CGPoint end = [pan locationInView:self.gameView];
            
            CGPoint centerOfSelectedObject = [self centerOfObject:self.selectedObject];
            
            double startAngle = angleFromPointToPoint(centerOfSelectedObject, start);
            double endAngle = angleFromPointToPoint(centerOfSelectedObject, end);
            
            if (isnan(startAngle)||isnan(endAngle)) {//without this code, lazers could actually disappear
                return;
            }
            
            double angleDifference = endAngle-startAngle;
            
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
                self.selectedObject.location = [self locationOfPoint:self.selectedObject.centerPoint];
                self.selectedObject.centerPoint = [self centerOfObject:self.selectedObject calculateFromLocation:YES];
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
    for (LMLazer *lazer in self.pointListsForLazer) {
        NSArray *pointList = self.pointListsForLazer[lazer];
        for (LMLazer *otherLazer in self.pointListsForLazer) {
            if (lazer!=otherLazer) {
                NSArray *otherPointList = self.pointListsForLazer[otherLazer];
                for (int pointIndex=0; pointIndex+1<pointList.count; pointIndex++) {
                    CGPoint a = [(LMPoint *)pointList[pointIndex] point];
                    CGPoint b = [(LMPoint *)pointList[pointIndex+1] point];
                    for (int otherPointIndex=0; otherPointIndex+1<otherPointList.count; otherPointIndex++) {
                        CGPoint c = [(LMPoint *)otherPointList[otherPointIndex] point];
                        CGPoint d = [(LMPoint *)otherPointList[otherPointIndex+1] point];
                        CGPoint intersection = intersectionOfSegments(a, b, c, d);
                        if (intersection.x || intersection.y) {
                            return YES;
                        }
                    }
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
        nameView.font=[UIFont systemFontOfSize:20];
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
        view.font = [UIFont systemFontOfSize:20];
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
            [(id)object setCenterPoint:[self centerOfObject:object calculateFromLocation:YES]];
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




#pragma mark - INTERSECTIONS

static CGPoint intersectionOfVerticalSegmentAndOther(CGPoint a, CGPoint b, CGPoint c, CGPoint d) {
    //check if other is vertical
    if (ABS(c.x-d.x)<.1) {
        return CGPointZero;
    }
    CGFloat x = a.x;
    CGFloat minX = MIN(c.x, d.x);
    CGFloat maxX = MAX(c.x, d.x);
    BOOL xInDomain = (x>=minX)&&(x<=maxX);
    if (!xInDomain) return CGPointZero;
    CGFloat minY = MIN(a.y, b.y);
    CGFloat maxY = MAX(a.y, b.y);
    CGFloat(^f)(CGFloat) = ^(CGFloat x) {
        double slope = (d.y-c.y)/(d.x-c.x);
        //y-c.y=slope(x-c.x)
        //intercept = c.y-slope*c.x
        double intercept = c.y-slope*c.x;
        return (CGFloat)(slope*x+intercept);
    };
    CGFloat y = f(x);
    BOOL yInRange = (y>=minY)&&(y<=maxY);
    if (!yInRange) return CGPointZero;
    return CGPointMake(x, y);
}

static CGPoint intersectionOfSegments(CGPoint a, CGPoint b, CGPoint c, CGPoint d) {//a-b intersect c-d
    //check for vertical-ness
    if (ABS(a.x-b.x)<.1) {//segment1 is vertical
        if (ABS(c.x-d.x)<.1) return CGPointZero;//both vertical, parallel
        return intersectionOfVerticalSegmentAndOther(a, b, c, d);
    }
    if (ABS(c.x-d.x)<.1) {
        return intersectionOfVerticalSegmentAndOther(c, d, a, b);
    }
    double slope1 = (a.y-b.y)/(a.x-b.x);
    //y-a.y=slope1(x-a.x)
    //b=a.y-slope1*a.x
    double intercept1 = a.y-slope1*a.x;
    double slope2 = (c.y-d.y)/(c.x-d.x);
    if (slope1==slope2) return CGPointZero;//parallel
    //y-c.y=slope2(x-c.x)
    //b=c.y-slope2*c.x
    double intercept2 = c.y-slope2*c.x;
    //y=slope1*x+intercept1
    //y=slope2*x+intercept2
    //slope1*x+intercept1=slope2*x+intercept2
    //x(slope1-slope2)=intercept2-intercept1
    //x=(intercept2-intercept1)/(slope1-slope2)
    CGFloat x = (intercept2-intercept1)/(slope1-slope2);
    
    CGFloat minX1 = MIN(a.x, b.x);
    CGFloat maxX1 = MAX(a.x, b.x);
    if (x<minX1||x>maxX1) return CGPointZero;
    CGFloat minX2 = MIN(c.x, d.x);
    CGFloat maxX2 = MAX(c.x, d.x);
    if (x<minX2||x>maxX2) return CGPointZero;
    //y=slope1*x+intercept1
    CGFloat y = slope1*x+intercept1;
    return CGPointMake(x, y);
}

static BOOL pointBetweenPoints(CGPoint pointMaybeBetween, CGPoint corner1, CGPoint corner2) {
    double minX = MIN(corner1.x, corner2.x);
    double maxX = MAX(corner1.x, corner2.x);
    double minY = MIN(corner1.y, corner2.y);
    double maxY = MAX(corner1.y, corner2.y);
    BOOL xInBetween = (pointMaybeBetween.x<=maxX) && (pointMaybeBetween.x>=minX);
    BOOL yInBetween = (pointMaybeBetween.y<=maxY) && (pointMaybeBetween.y>=minY);
    return xInBetween&&yInBetween;
}

//if two intersections, return the one closest to point1
static CGPoint intersectionOfSegmentAndCircle(CGPoint point1, CGPoint point2, CGPoint center, CGFloat radius) {
    //http://mathworld.wolfram.com/Circle-LineIntersection.html
    //finds intersection of line and circle centered at (0,0)
    
    //shift segment to when translate circle to (0,0)
    point1.x-=center.x;
    point1.y-=center.y;
    point2.x-=center.x;
    point2.y-=center.y;
    //remember to shift points back at the end
    
    double x1 = point1.x;
    double x2 = point2.x;
    double y1 = point1.y;
    double y2 = point2.y;
    
    double(^squared)(double) = ^(double x) {return x*x;};
    double(^sign)(double) = ^(double x) {if (x<0) return -1.0; return 1.0;};
    
    double dx = x2-x1;
    double dy = y2-y1;
    double dr = sqrt(squared(dx)+squared(dy));
    double D = x1*y2-x2*y1;//oops, had this being addition for a long time
    
    double discriminant = squared(radius)*squared(dr) - squared(D);
    if (discriminant<0) {//no intersection!
        return CGPointZero;
    }
    double sqrtOfDiscriminant = sqrt(discriminant);
    double denominator = squared(dr);
    
    //x-coords
    double xAddedOrSubtracted = sign(dy)*dx*sqrtOfDiscriminant;
    double xBeforePlusMinus = D*dy;
    double intersectionx1 = (xBeforePlusMinus+xAddedOrSubtracted)/denominator;
    double intersectionx2 = (xBeforePlusMinus-xAddedOrSubtracted)/denominator;
    
    //y-coords
    double yAddedOrSubtracted = ABS(dy)*sqrtOfDiscriminant;
    double yBeforePlusMinus = -1*D*dx;
    double intersectiony1 = (yBeforePlusMinus+yAddedOrSubtracted)/denominator;
    double intersectiony2 = (yBeforePlusMinus-yAddedOrSubtracted)/denominator;
    
    CGPoint intersection1 = CGPointMake(intersectionx1, intersectiony1);
    CGPoint intersection2 = CGPointMake(intersectionx2, intersectiony2);
    
    BOOL firstInBounds = pointBetweenPoints(intersection1, point1, point2);
    BOOL secondInBounds = pointBetweenPoints(intersection2, point1, point2);
    
    if (firstInBounds&&secondInBounds) {
        CGFloat distanceToFirst = CGPointDistance(point1, intersection1);
        CGFloat distanceToSecond= CGPointDistance(point1, intersection2);
        
        if (distanceToFirst<distanceToSecond) {//intersection1 is closer
            secondInBounds=NO;//do not use intersection2
        } else {//intersection2 is closer
            firstInBounds=NO;//do not use intersection1
        }
    }
    
    intersection1.x+=center.x;
    intersection1.y+=center.y;
    intersection2.x+=center.x;
    intersection2.y+=center.y;
    
    
    
    if (firstInBounds) {
        return intersection1;
    } else if (secondInBounds) {
        return intersection2;
    } else {
        return CGPointZero;
    }
}

#define BEAM_LENGTH 1000 //really big number

static CGPoint endOfBeam(LMGBeamRay beam) {
    CGPoint beamEnd = beam.start;
    beamEnd.x+=BEAM_LENGTH*cos(beam.angle);
    beamEnd.y+=BEAM_LENGTH*sin(beam.angle);
    return beamEnd;
}

static CGPoint betterIntersectionWithBeam(CGPoint intersection1, CGPoint intersection2, LMGBeamRay beam) {
    if (intersection1.x==0 && intersection1.y==0) {
        return intersection2;
    } else if (intersection2.x==0 && intersection2.y==0) {
        return intersection1;
    }
    
    //both intersections are valid
    
    if (CGPointDistance(intersection1, beam.start)<CGPointDistance(intersection2, beam.start)) { //intersection1 is closer
        return intersection1;
    } else {
        return intersection2;
    }
}

//input rectangle defined by line (with endpoints) and thickness
//for example, this can be used to find the intersection of a beam and a wall, or a beam and a mirror
static CGPoint intersectionOfRectangleWithBeam(CGPoint line1, CGPoint line2, CGFloat thickness, LMGBeamRay beam) {
    
    CGPoint beamStart = beam.start;
    CGPoint beamEnd = endOfBeam(beam);
    
    double halfThickness = thickness/2.0;
    double rectAngle = atan((line2.y-line1.y)/(line2.x-line1.x));
    double complement = M_PI/2-rectAngle;
    
    //make 4 intersections and find best intersection
    //for simplicity, assume line1 is down and on left, line2 is up and on right. math should work out whether this is true or not
    //find corners of rectangle
    CGFloat xDifference = cos(complement)*halfThickness;
    CGFloat yDifference = sin(complement)*halfThickness;
    CGPoint bottomRight = CGPointMake(line1.x+xDifference, line1.y-yDifference);
    CGPoint bottomLeft = CGPointMake(line1.x-xDifference, line1.y+yDifference);
    CGPoint topRight = CGPointMake(line2.x+xDifference, line2.y-yDifference);
    CGPoint topLeft = CGPointMake(line2.x-xDifference, line2.y+yDifference);
    
    //now I have corners of rectangle, find intersections
    //find best intersection
    CGPoint intersection = intersectionOfSegments(beamStart, beamEnd, bottomRight, bottomLeft); //bottom of rect
    intersection = betterIntersectionWithBeam(intersection, intersectionOfSegments(beamStart, beamEnd, bottomLeft, topLeft), beam); //left of rect
    intersection = betterIntersectionWithBeam(intersection, intersectionOfSegments(beamStart, beamEnd, bottomRight, topRight), beam); //right of rect
    intersection = betterIntersectionWithBeam(intersection, intersectionOfSegments(beamStart, beamEnd, topRight, topLeft), beam);//top of rect
    
    return intersection;
}

#define MIRROR_LENGTH 26.0
#define IPAD_MIRROR_LENGTH 53.0

//use for all rectangular objects
- (CGPoint)pointWhereBeam:(LMGBeamRay)beam hitsRectangularObject:(LMObject *)object {
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessOfObject:object endpoints:&start :&end];
    return intersectionOfRectangleWithBeam(start, end, thickness, beam);
}

//boolean calculate forces calculation
- (CGPoint)centerOfObject:(LMObject *)object calculateFromLocation:(BOOL)calculate {
    if ([object respondsToSelector:@selector(centerPoint)] && !calculate) {
        return [(id)object centerPoint];
    }
    
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    CGPoint center = CGPointMake(unitWidth*(object.location.horizontalIndex+.5), unitHeight*(object.location.verticalIndex+.5));
    return center;
}

- (CGPoint)centerOfObject:(LMObject *)object {
    return [self centerOfObject:object calculateFromLocation:NO];
}

//returns point on edge of goal
- (CGPoint)pointWhereBeam:(LMGBeamRay)beam hitsGoal:(LMGoal *)goal {
    CGPoint beamStart = beam.start;
    CGPoint beamEnd = endOfBeam(beam);
    
    static double radius=0;
    if (!radius) {
        radius = GOAL_RADIUS;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            radius = IPAD_GOAL_RADIUS;
        }
    }
    CGPoint center = [self centerOfObject:goal];
    return intersectionOfSegmentAndCircle(beamStart, beamEnd, center, radius);
}

#define LAZER_THICKNESS 6
#define IPAD_LAZER_THICKNESS 10
#define LAZER_PROTRUSION 4
#define IPAD_LAZER_PROTRUSION 10
#define LAZER_RADIUS .2

- (CGPoint)pointWhereBeam:(LMGBeamRay)beam hitsLazer:(LMLazer *)lazer {
    CGPoint beamStart = beam.start;
    CGPoint beamEnd = endOfBeam(beam);
    
    double radius = MIN(self.unitWidth, self.unitHeight)*LAZER_RADIUS;
    CGPoint intersectCircularPart = intersectionOfSegmentAndCircle(beamStart, beamEnd, [self centerOfObject:lazer], radius);
    
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessOfObject:lazer endpoints:&start :&end];
    
    CGPoint intersectRectangularPart = intersectionOfRectangleWithBeam(start, end, thickness, beam);
    
    if (CGPointEqualToPoint(intersectCircularPart, CGPointZero)) {
        return intersectRectangularPart;
    } else if (CGPointEqualToPoint(intersectRectangularPart, CGPointZero)) {
        return intersectCircularPart;
    }//return closest to beam start
    return CGPointDistance(beamStart, intersectCircularPart)<CGPointDistance(beamStart, intersectRectangularPart) ? intersectCircularPart : intersectRectangularPart;
}

#define BUTTON_THICKNESS 5 //buttons are this thickness always. some other indication to show it's activated
#define DOOR_THICKNESS 7
#define WALL_THICKNESS 3

#define MIRROR_WIDTH 3.0

//returns thickness and endpoints of object. like inputs to intersectionOfRectangleWithBeam()
- (CGFloat)thicknessOfObject:(LMObject *)object endpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    CGPoint start;
    CGPoint end;
    CGFloat thickness;
    
    
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    
    if ([object isKindOfClass:[LMWallSegment class]]) {
        LMWallSegment *wall = (LMWallSegment *)object;
        
        CGFloat x = unitWidth*wall.location.horizontalIndex;
        CGFloat y = unitHeight*wall.location.verticalIndex;
        
        if (wall.orientation==OrientationBottom) {
            start= CGPointMake(x, y+unitHeight);
            end = CGPointMake(x+unitWidth, y+unitHeight);
        } else if (wall.orientation==OrientationTop) {
            start = CGPointMake(x, y);
            end=CGPointMake(x+unitWidth, y);
        } else if (wall.orientation==OrientationRight) {
            start = CGPointMake(x+unitWidth, y);
            end = CGPointMake(x+unitWidth, y+unitHeight);
        } else if (wall.orientation==OrientationLeft) { //left
            start = CGPointMake(x, y);
            end = CGPointMake(x, y+unitHeight);
        } else if (wall.orientation==OrientationDiagonalTopToBottom) {
            start = CGPointMake(x, y);
            end = CGPointMake(x+unitWidth, y+unitHeight);
        } else {
            start = CGPointMake(x, y+unitHeight);
            end = CGPointMake(x+unitWidth, y);
        }
        
        thickness = WALL_THICKNESS;
    } else if ([object isKindOfClass:[LMButton class]]) {
        LMButton *button = (LMButton *)object;
        thickness = BUTTON_THICKNESS; //always use compressed button thickness to prevent flickering
        /*if (!button.isDepressed) {
            thickness = BUTTON_THICKNESS;
        }*/
        
        CGFloat x = unitWidth*button.location.horizontalIndex;
        CGFloat y = unitHeight*button.location.verticalIndex;
        CGFloat buttonLength = BUTTON_LENGTH;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            buttonLength=IPAD_BUTTON_LENGTH;
        }
        if (button.orientation==OrientationBottom) {
            start= CGPointMake(x+unitWidth/2-buttonLength/2, y+unitHeight-thickness/2);
            end = CGPointMake(x+unitWidth/2+buttonLength/2, y+unitHeight-thickness/2);
        } else if (button.orientation==OrientationTop) {
            start = CGPointMake(x+unitWidth/2-buttonLength/2, y+thickness/2);
            end=CGPointMake(x+unitWidth/2+buttonLength/2, y+thickness/2);
        } else if (button.orientation==OrientationRight) {
            start = CGPointMake(x+unitWidth-thickness/2, y+unitHeight/2-buttonLength/2);
            end = CGPointMake(x+unitWidth-thickness/2, y+unitHeight/2+buttonLength/2);
        } else { //left
            start = CGPointMake(x+thickness/2, y+unitHeight/2-buttonLength/2);
            end = CGPointMake(x+thickness/2, y+unitHeight/2+buttonLength/2);
        }
        
        

    } else if ([object isKindOfClass:[LMMirror class]]) {
        LMMirror *mirror = (LMMirror *)object;
        
        CGPoint centerOfMirror = [self centerOfObject:mirror];
        
        double angle = mirror.angle;
        double mirrorLength = MIRROR_LENGTH;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            mirrorLength=IPAD_MIRROR_LENGTH;
        }
        double xDifference = mirrorLength/2*cos(angle);
        double yDifference = mirrorLength/2*sin(angle);
        start = CGPointMake(centerOfMirror.x+xDifference, centerOfMirror.y+yDifference);
        end = CGPointMake(centerOfMirror.x-xDifference, centerOfMirror.y-yDifference);
        
        thickness = MIRROR_WIDTH;
        
    } else if ([object isKindOfClass:[LMLazer class]]) {
        LMLazer *lazer = (LMLazer *)object;
        double radius = MIN(self.unitWidth, self.unitHeight)*LAZER_RADIUS;
        start = [self centerOfObject:lazer];
        double protrusion = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_LAZER_PROTRUSION : LAZER_PROTRUSION;
        protrusion+=radius;
        end = CGPointMake(start.x+protrusion*cos(lazer.angle), start.y+protrusion*sin(lazer.angle));
        thickness = UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad ? IPAD_LAZER_THICKNESS : LAZER_THICKNESS;
        
    } else if ([object isKindOfClass:[LMDoor class]]) {
        LMDoor *door = (LMDoor *)object;
        double angle = door.angle;
        double length = [self unitHeight];
        double xDifference = length*cos(angle);
        double yDifference = length*sin(angle);
        start = [self pointForOrientation:[door hinge] atLocation:door.location];
        end = CGPointMake(start.x+xDifference, start.y-yDifference);
        
        thickness = DOOR_THICKNESS;
        
    } else {
        NSLog(@"Cannot find thickness or endpoints of %@", object);
        abort();
    }
    
    *end1 = start;
    *end2 = end;
    return thickness;
}

//returns the point where a given beam hits a given object. If there is no intersection, returns CGPointZero
- (CGPoint)pointWhereBeam:(LMGBeamRay)beam hitsObject:(LMObject *)object {
    if ([object isKindOfClass:[LMLazer class]]) {
        return [self pointWhereBeam:beam hitsLazer:(LMLazer *)object];
    }
    else if ([object isKindOfClass:[LMGoal class]]) {
        return [self pointWhereBeam:beam hitsGoal:(LMGoal *)object];
    }
    else if ([object isKindOfClass:[LMLazer class]]) {
        return [self pointWhereBeam:beam hitsLazer:(LMLazer *)object];
    }
    else {//object must be rectangular
        return [self pointWhereBeam:beam hitsRectangularObject:object];
    }
}

#define UNCHECKED_BOUNCE_DISTANCE 0.5 //this is the maximum distance between points of intersection

//returns NSSet * of LMObjects and CGPoint * of intersection
- (NSSet *)objectsTouchedByBeam:(LMGBeamRay)beam atPoint:(CGPoint *)outputPoint {
    
    NSOrderedSet *allObjects = [self.game allObjects];
    
    NSMutableSet *objectsTouched = [NSMutableSet setWithCapacity:allObjects.count];
    LMObject *touchedClosest;
    CGPoint pointOfTouch;
    CGFloat distanceToTouch = MAXFLOAT;//big number. for any closer touches, reset this number
    
    for (LMObject *object in allObjects) {
        CGPoint point = [self pointWhereBeam:beam hitsObject:object];
        if (point.x||point.y) {
            //touched object
            //calculate distance between this new object and the beam start
            CGFloat newDistance = CGPointDistance(point, beam.start);
            
            CGFloat difference = distanceToTouch-newDistance;
            
            //if the distances are almost equal, add both to the set
            if (ABS(difference)<UNCHECKED_BOUNCE_DISTANCE) {
                [objectsTouched addObject:object];
                [objectsTouched addObject:touchedClosest];
            } else if (difference>0 && objectsTouched.count) { //reset
                objectsTouched = [NSMutableSet setWithCapacity:allObjects.count];
            }
            
            //if it's closer than the previous one, this is the better intersection
            if (difference>0) {
                distanceToTouch = newDistance;
                
                touchedClosest=object;
                [objectsTouched addObject:object];
                pointOfTouch=point;
            }
        }
    }
    *outputPoint=pointOfTouch;
    return objectsTouched;
}


#pragma mark - Interpreter

- (void)destroyObject:(LMObject *)object {
    self.changingObjects=nil;
    [self.game destroyObject:object];
    
    if ([self.selectedObject respondsToSelector:@selector(setObjectTouched:)]) {
        [(LMLazer *)self.selectedObject setObjectTouched:nil];
        [self setBeamForLazer:(LMLazer *)self.selectedObject];
    }
    
    [self.gameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
    [self.selectedGameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
}

- (BOOL)color:(LMColor)color bounceOffColor:(LMColor)objectColor {
    return color==objectColor||(objectColor==ColorLightGray)||(objectColor==ColorWhite);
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

- (void)activateGoal:(LMGoal *)goal {
    [goal setActivated:YES];
    if ([self allGoalsActivated]) {//every goal is activated
        [self performSelector:@selector(gameOver) withObject:nil afterDelay:GOAL_DELAY];//finish drawing, etc.
    }
    [self.highlightGameView setNeedsDisplay];
}

- (void)object:(LMObject *)object wasTouchedByBeamOfLazer:(LMLazer *)lazer {
    LMColor color = lazer.color;
    if ([self color:color bounceOffColor:object.color]) {
        return;
    } else if ([object isMemberOfClass:[LMMirror class]]) {
        //beam destroys mirrors with higher wavelength
        if (color<object.color) {
            [self destroyObject:object];
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                [self.gameView update];
            }];
        }
        //otherwise beam does nothing. it is not powerful enough
    } else if ([object isMemberOfClass:[LMButton class]]) {
        lazer.objectTouched=object;
        [self.buttonsPressed addObject:object];
        [(LMButton *)object setActivated:YES];
        self.changingObjects=nil;
        [self.gameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
        [self.highlightGameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:0];
    } else if ([object isKindOfClass:[LMGoal class]]) {
        lazer.objectTouched=object;
        [self activateGoal:(LMGoal *)object];
    }
}

- (void)lazerRemovedFromObject:(LMObject *)object {//lazer no longer activating object (object still might be activated by other lazers)
    if (!object) return;
    for (LMLazer *lazer in self.game.lazers) {
        if (lazer.objectTouched==object) {
            return;
        }
    }
    if ([object absorbtionDoesSomething]) {
        [(id)object setActivated:NO];
    }
    if ([self.buttonsPressed containsObject:object]) {
        [self.buttonsPressed removeObject:object];
    }
    self.changingObjects=nil;
    [self.gameView setNeedsDisplay];
    [self.highlightGameView setNeedsDisplay];
}

#define LINE_WIDTH 2

- (UIBezierPath *)beamPathForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {
    id previousTouchedObject = lazer.objectTouched;
    NSArray *points = [self pointListForLazer:lazer center:center startAngle:startAngle];
    if (lazer.objectTouched!=previousTouchedObject) {
        [self lazerRemovedFromObject:previousTouchedObject];
    }
    [self object:lazer.objectTouched wasTouchedByBeamOfLazer:lazer];
    
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:[(LMPoint *)[points objectAtIndex:0] point]];
    points = [points subarrayWithRange:NSMakeRange(1, points.count-1)];
    for (LMPoint *lmPoint in points) {
        CGPoint point = lmPoint.point;
        [path addLineToPoint:point];
    }
#define PIXEL_WIDTH 0
    CGFloat lineWidth = LINE_WIDTH;
    if (PIXEL_WIDTH) {
        lineWidth = 1/self.gameView.contentScaleFactor;
    }
    [path setLineWidth:lineWidth];
    
    path.lineJoinStyle=kCGLineJoinBevel;
    path.lineCapStyle=kCGLineCapRound;
    return path;
}

- (double)reflectingAngleOfObject:(LMObject *)object atPoint:(CGPoint)point {
    if ([object isKindOfClass:[LMGoal class]]) {//circle, find angle of tangent at point
        CGPoint center = [self centerPointForObjectAtLocation:object.location];
        double slopeOfRadius = (center.y-point.y)/(center.x-point.x);
        double perpendicularSlope = -1/slopeOfRadius;
        double angle = atan(perpendicularSlope);
        return angle;
        
    } else if ([object isKindOfClass:[LMWallSegment class]]||[object isKindOfClass:[LMButton class]]||[object isKindOfClass:[LMMirror class]]||[object isKindOfClass:[LMDoor class]]) { //object can be represented by a rectangle with endpoints and thickness
        CGPoint start;
        CGPoint end;
        CGFloat thickness = [self thicknessOfObject:object endpoints:&start :&end];
        //if the point is within thickness/2 of start or end, object has been hit on the edge
        double maxDistanceToEdge = thickness/2;
        if (CGPointDistance(point, start)<maxDistanceToEdge || CGPointDistance(point, end)<maxDistanceToEdge) {
            return [object reflectingAngle]-M_PI/2;
        } else {
            return [object reflectingAngle];
        }
    } else if ([object isKindOfClass:[LMLazer class]]) {
        CGFloat radius = MIN(self.unitWidth, self.unitHeight)*LAZER_RADIUS;
        CGPoint center = [self centerOfObject:object];
        if (ABS(CGPointDistance(center, point) - radius) < .01) {
            //on circular part
            double slopeOfRadius = (center.y-point.y)/(center.x-point.x);
            double perpendicularSlope = -1/slopeOfRadius;
            double angle = atan(perpendicularSlope);
            return angle;
        } else {
            CGPoint start;
            CGPoint end;
            CGFloat thickness = [self thicknessOfObject:object endpoints:&start :&end];
            //if the point is within thickness/2 of start or end, object has been hit on the edge
            double maxDistanceToEdge = thickness/2;
            if (CGPointDistance(point, start)<maxDistanceToEdge || CGPointDistance(point, end)<maxDistanceToEdge) {
                return [(LMLazer *)object angle]-M_PI/2;
            } else {
                return [(LMLazer *)object angle];
            }
        }
    } else {
        return [object reflectingAngle];
    }
}

static BOOL isRightAngle(double angle) {
#define RIGHT_VARIANCE .01
    double cosine = ABS(cos(angle));
    return cosine<RIGHT_VARIANCE||(ABS(1-cosine)<RIGHT_VARIANCE);
}

//bounce an angle off of many objects at once
- (double)reflectAngle:(double)angle offObjects:(NSSet *)objects atPoint:(CGPoint)point {
    //remove duplicates, a and a should not exist together
    NSMutableSet *angles = [NSMutableSet setWithCapacity:objects.count];
    for (LMObject *object in objects) {
        [angles addObject:[NSNumber numberWithDouble:[self reflectingAngleOfObject:object atPoint:point]]];
    }
    
    for (NSNumber *angleNumber in angles) {
        CGFloat bounceAngle = [angleNumber floatValue];
        CGFloat difference = angle-bounceAngle;
        angle = bounceAngle-difference;
    }
    
    return angle;
}

#define YELLOW_POWER 8
#define BLUE_POWER 11
#define GREEN_POWER 9
#define ORANGE_POWER 7
#define RED_POWER 5

- (BOOL)rightAngles {
    return [self.game.challenge isEqualToString:CHALLENGE_RIGHT_ANGLES];
}

- (NSArray *)pointListForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {//returns nsarray of lmpoints
    lazer.objectTouched=nil;
    NSMutableArray *list = [NSMutableArray array];
    [list addObject:[LMPoint point:center]];
    CGPoint rayStart = center;
    
    CGFloat beamPower = 0;
    if (self.game.levelType==LMLevelFoggy) {
        switch (lazer.color) {
            case ColorBlue:
                beamPower=BLUE_POWER;
                break;
                
            case ColorGreen:
                beamPower=GREEN_POWER;
                break;
                
            case ColorYellow:
                beamPower=YELLOW_POWER;
                break;
                
            case ColorOrange:
                beamPower=ORANGE_POWER;
                break;
                
            case ColorRed:
                beamPower=RED_POWER;
                break;
                
            default:
                NSLog(@"No Such Lazer Color");
                abort();
        }
        beamPower*=[self unitWidth]; //in pixel distance
    } else if (self.game.levelType==LMLevelClear) {
        beamPower = 50*[self unitWidth];
    }
    BOOL shouldContinue = self.game.levelType==LMLevelClear;
    
    
    CGFloat angle = startAngle;
    LMColor lazerColor = lazer.color;
    
    //implement ray casting
    while (beamPower>0) { //still have power. power can be removed by distance and absorbtion
        
        //make a ray
        LMGBeamRay ray = beamRayMake(rayStart, angle);
        CGPoint intersection;
        CGPoint rayEnd = rayStart;
        CGFloat distance; //distance between rayStart and rayEnd
        NSSet *objectsTouched = [self objectsTouchedByBeam:ray atPoint:&intersection];
        LMObject *objectTouched = [objectsTouched anyObject];
        
        if (objectTouched) {
            //find distance between intersection and rayStart
            CGFloat distanceToIntersection = CGPointDistance(intersection, rayStart);
            //if this distance is greater than beamPower, go with the end of the beam as determined by beamPower
            if (distanceToIntersection>beamPower && !shouldContinue) {
                //no object was touched (fizzled out first). Stop beam when beamPower is 0
                distance = beamPower;
                
                rayEnd.x+=distance*cosf(angle);
                rayEnd.y+=distance*sinf(angle);
                
            } else { //object was touched
                rayEnd = intersection;
                
                //check if should bounce
                BOOL shouldBounce = YES;
                for (LMObject *maybeBouncyObject in objectsTouched) { //must bounce off all objects touched
                    shouldBounce = shouldBounce && [self color:lazerColor bounceOffColor:maybeBouncyObject.color];
                }
                if (shouldBounce) {
                    distance = distanceToIntersection;
                    //bounce angle off of every object touched
                    angle = [self reflectAngle:angle offObjects:objectsTouched atPoint:intersection];
                    
                } else {
                    //don't bounce, get absorbed
                    distance = beamPower;
                    //absorbtion makes things happen
                    lazer.objectTouched = objectTouched;
                }
            }
            
        } else {
            //no object was touched. Stop beam when beamPower is 0
            distance = beamPower;
            
            
            rayEnd.x+=distance*cosf(angle);
            rayEnd.y+=distance*sinf(angle);
        }
        
        //set rayStart and add to array of points
        [list addObject:[LMPoint point:rayEnd]];
        rayStart = rayEnd;
        
        if (objectTouched && beamPower>0) {
            rayStart.y+=UNCHECKED_BOUNCE_DISTANCE * sinf(angle);
            rayStart.x+=UNCHECKED_BOUNCE_DISTANCE * cosf(angle);
            [list addObject:[LMPoint point:rayStart]];
        }
        
        //decrease beamPower by the length of beam used
        beamPower -= distance;
    }
    NSArray *pointList = [list copy];
    [self.pointListsForLazer setObject:pointList forKey:lazer];
    return pointList;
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

- (void)setBeamForLazer:(LMLazer *)lazer {
    if (lazer.isOn) {
        CGPoint center = [self centerOfObject:lazer];
        double radius = MIN(self.unitWidth, self.unitHeight)*LAZER_RADIUS;
        double protrusion = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_LAZER_PROTRUSION : LAZER_PROTRUSION;
        protrusion+=radius+.1;
        center.x+=protrusion*cos(lazer.angle);
        center.y+=protrusion*sin(lazer.angle);
        UIBezierPath *beam = [self beamPathForLazer:lazer center:center startAngle:lazer.angle];
        if (self.game.levelType==LMLevelFoggy || BETA) {
            lazer.beam = beam;
        }
    } else {
        id untouched = lazer.objectTouched;
        lazer.objectTouched=nil;
        [self lazerRemovedFromObject:untouched];
        lazer.beam=nil;
        [self.pointListsForLazer removeObjectForKey:lazer];
    }
}

#define SELECTABLE_MIRROR_ANGLE M_PI_4

#define GOAL_HIGHLIGHT 4
#define BUTTON_HIGHLIGHT 3

- (UIBezierPath *)highlightForObject:(LMObject *)object {
    UIBezierPath *path;
    
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    
    if ([object isMemberOfClass:[LMButton class]]) {
        LMButton *button = (LMButton *)object;
        CGFloat buttonThickness = BUTTON_THICKNESS;
        
        CGFloat buttonLength = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_LENGTH : BUTTON_LENGTH;
        CGFloat x = unitWidth*button.location.horizontalIndex;
        CGFloat y = unitHeight*button.location.verticalIndex;
        
        if (button.orientation==OrientationRight||button.orientation==OrientationLeft) {
            //on the side
            if (button.orientation==OrientationLeft) {
                x+=WALL_THICKNESS/2.0;
            } else {
                x+=unitWidth;
                x-=WALL_THICKNESS/2.0;
                x-=buttonThickness;
            }
            
            y+=unitHeight/2;
            y-=buttonLength/2;
            
        } else {//top or bottom
            if (button.orientation==OrientationTop) {
                y+=WALL_THICKNESS/2.0;
            } else {
                y+=unitHeight;
                y-=WALL_THICKNESS/2.0;
                y-=buttonThickness;
            }
            
            x+=unitWidth/2;
            x-=buttonLength/2;
        }
        CGFloat width = buttonLength;
        CGFloat height = buttonThickness;
        if (button.orientation==OrientationRight||button.orientation==OrientationLeft) {
            width=buttonThickness;
            height=buttonLength;
        }
        
        CGRect buttonRect = CGRectMake(x-BUTTON_HIGHLIGHT, y-BUTTON_HIGHLIGHT, width+2*BUTTON_HIGHLIGHT, height+2*BUTTON_HIGHLIGHT);
        path = [UIBezierPath bezierPathWithRect:buttonRect];
        
    } else if ([object isMemberOfClass:[LMGoal class]]) {
        LMGoal *goal = (LMGoal *)object;
        CGFloat x = unitWidth*(goal.location.horizontalIndex+.5);
        CGFloat y = unitHeight*(goal.location.verticalIndex+.5);
        double radius = GOAL_RADIUS;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            radius = IPAD_GOAL_RADIUS;
        }
        radius+=GOAL_HIGHLIGHT;
        CGPoint center = CGPointMake(x, y);
        path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
    }
    
    return path;
}

- (UIBezierPath *)pathForObject:(id)object {
    UIBezierPath *path;
    if ([object isKindOfClass:[LMObject class]]) {
        CGFloat unitWidth = [self unitWidth];
        CGFloat unitHeight = [self unitHeight];
        
        if ([object isMemberOfClass:[LMWallSegment class]]) {
            LMWallSegment *wall = object;
            CGFloat width;
            CGFloat height;
            
            CGFloat x = unitWidth*wall.location.horizontalIndex;
            CGFloat y = unitHeight*wall.location.verticalIndex;
            if (wall.orientation==OrientationBottom||wall.orientation==OrientationTop) {
                width=unitWidth;
                height = WALL_THICKNESS;
                y-=WALL_THICKNESS/2.0;
                if (wall.orientation==OrientationBottom) y+=unitHeight;
            } else if (wall.orientation==OrientationLeft||wall.orientation==OrientationRight) {
                height = unitHeight;
                width=WALL_THICKNESS;
                x-=WALL_THICKNESS/2.0;
                if (wall.orientation==OrientationRight) x+=unitWidth;
            } else {
                //x+=WALL_THICKNESS/2.;
                width=WALL_THICKNESS;
                height=sqrt(2)*unitHeight;
                x=-WALL_THICKNESS/2.;
                y=-sqrt(2)*unitHeight/2.;
            }
            
            CGRect rect = CGRectMake(x, y, width, height);
            path=[UIBezierPath bezierPathWithRect:rect];
            path.lineJoinStyle=kCGLineCapSquare;
            
            if (wall.orientation==OrientationDiagonalTopToBottom||wall.orientation==OrientationDiagonalBottomToTop) {
                CGFloat angle = M_PI/4;
                if (wall.orientation==OrientationDiagonalTopToBottom) angle*=-1;
                [path applyTransform:CGAffineTransformMakeRotation(angle)];
                [path applyTransform:CGAffineTransformMakeTranslation(unitWidth*(wall.location.horizontalIndex+.5), unitHeight*(wall.location.verticalIndex+.5))];
            }
            
        } else if ([object isMemberOfClass:[LMLazer class]]) {
            LMLazer *lazer = object;
            CGPoint center = [self centerOfObject:lazer];
            path = [self pathForLazer];
            
            CGAffineTransform transform = CGAffineTransformMakeRotation(lazer.angle);
            [path applyTransform:transform];
            transform = CGAffineTransformMakeTranslation(center.x, center.y);
            [path applyTransform:transform];
            
            [self setBeamForLazer:lazer];
            
            path.lineJoinStyle=kCGLineCapRound;
        
        } else if ([object isMemberOfClass:[LMMirror class]]) {
            
            LMMirror *mirror = object;
            CGPoint center = [self centerOfObject:mirror];
            path = [self pathForMirror];
            [path applyTransform:CGAffineTransformMakeRotation(-1*SELECTABLE_MIRROR_ANGLE)];
            [path applyTransform:CGAffineTransformMakeRotation(mirror.angle)];
            [path applyTransform:CGAffineTransformMakeTranslation(center.x, center.y)];
            
            path.lineJoinStyle=kCGLineCapRound;
            
        } else if ([object isMemberOfClass:[LMButton class]]) {
            LMButton *button = object;
            CGFloat buttonThickness = BUTTON_THICKNESS;
            BOOL shouldBePressed = [self.buttonsPressed containsObject:button];
            if (shouldBePressed!=button.isActivated) { //redraw in a bit to register new collisions due to lazer activated
                [self.gameView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:.05];//reload
            }
            button.activated=shouldBePressed;
            
            CGFloat buttonLength = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_LENGTH : BUTTON_LENGTH;
            CGFloat x = unitWidth*button.location.horizontalIndex;
            CGFloat y = unitHeight*button.location.verticalIndex;
            
            if (button.orientation==OrientationRight||button.orientation==OrientationLeft) {
                //on the side
                if (button.orientation==OrientationLeft) {
                    x+=WALL_THICKNESS/2.0;
                } else {
                    x+=unitWidth;
                    x-=WALL_THICKNESS/2.0;
                    x-=buttonThickness;
                }
                
                y+=unitHeight/2;
                y-=buttonLength/2;
                
            } else {//top or bottom
                if (button.orientation==OrientationTop) {
                    y+=WALL_THICKNESS/2.0;
                } else {
                    y+=unitHeight;
                    y-=WALL_THICKNESS/2.0;
                    y-=buttonThickness;
                }
                
                x+=unitWidth/2;
                x-=buttonLength/2;
            }
            CGFloat width = buttonLength;
            CGFloat height = buttonThickness;
            if (button.orientation==OrientationRight||button.orientation==OrientationLeft) {
                width=buttonThickness;
                height=buttonLength;
            }
            
            CGRect buttonRect = CGRectMake(x, y, width, height);
            path = [UIBezierPath bezierPathWithRect:buttonRect];
        } else if ([object isMemberOfClass:[LMGoal class]]) {
            LMGoal *goal = object;
            CGFloat x = unitWidth*(goal.location.horizontalIndex+.5);
            CGFloat y = unitHeight*(goal.location.verticalIndex+.5);
            double radius = GOAL_RADIUS;
            if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
                radius = IPAD_GOAL_RADIUS;
            }
            CGPoint center = CGPointMake(x, y);
            path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
        } else if ([object isMemberOfClass:[LMDoor class]]) {
            LMDoor *door = object;
            CGPoint start;
            CGPoint end;
            double thickness = [self thicknessOfObject:object endpoints:&start :&end];
            double length = [self unitHeight];
            path = [UIBezierPath bezierPathWithRect:CGRectMake(0, -.5*thickness, length, thickness)];
            [path applyTransform:CGAffineTransformMakeRotation(-door.angle)];
            [path applyTransform:CGAffineTransformMakeTranslation(start.x, start.y)];
            
            path.lineJoinStyle=kCGLineCapSquare;
        }
    }
    
    path.lineCapStyle=kCGLineCapRound;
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

- (NSArray *)strokedPathColorsForView:(LMView *)view {
    NSMutableArray *paths;
    NSMutableArray *colors;
    if (view.type==DisplaySelected && ([self.selectedObject isKindOfClass:[LMMirror class]]/* || [self.selectedObject isKindOfClass:[LMLazer class]]*/)) {//when mirror (or lazer, maybe) is selected, beams must be constantly changing
        paths = [NSMutableArray array];
        colors = [NSMutableArray array];
        for (LMLazer *lazer in self.game.lazers) {
            [self setBeamForLazer:lazer];
            if (lazer.beam) {
                [paths addObject:lazer.beam];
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
                UIBezierPath *beam = [object beam];
                if (!path) {
                    path = beam;
                } else {
                    [path appendPath:beam];
                }
            }
        }
    } else if (view.type==DisplayChanging && ![self.selectedObject isKindOfClass:[LMMirror class]]) {//lazer beams, only if mirror is not selected
        if (n<[self changingObjects].count) {
            id object = [self changingObjects][n];
            if ([object isKindOfClass:[LMLazer class]]) {
                if ([object isOn]) {
                    path = [object beam];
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

- (UIBezierPath *)pathForLazer {
    CGFloat unitHeight = [self unitHeight];
    CGFloat unitWidth = [self unitWidth];
    
    CGFloat radius = MIN(unitWidth, unitHeight)*LAZER_RADIUS;
    UIBezierPath *path=[UIBezierPath bezierPathWithArcCenter:CGPointZero radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
    
    CGRect rect;//on the right, transform from there
    
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPhone) {
        rect.size.height = LAZER_THICKNESS;
        rect.size.width=LAZER_PROTRUSION+radius;
        rect.origin.x=0;
        rect.origin.y=LAZER_THICKNESS/-2.0;
    } else {//ipad
        rect.size.height = IPAD_LAZER_THICKNESS;
        rect.size.width=IPAD_LAZER_PROTRUSION+radius;
        rect.origin.x=0;
        rect.origin.y=IPAD_LAZER_THICKNESS/-2.0;
    }
    
    [path appendPath:[UIBezierPath bezierPathWithRect:rect]];

    return path;
}

- (UIBezierPath *)pathForMirror {
    double mirrorLength = MIRROR_LENGTH;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        mirrorLength = IPAD_MIRROR_LENGTH;
    }
    CGRect mirrorRect = CGRectMake(-.5*mirrorLength, MIRROR_WIDTH/-2, mirrorLength, MIRROR_WIDTH);
    UIBezierPath *path = [UIBezierPath bezierPathWithRect:mirrorRect];
    [path applyTransform:CGAffineTransformMakeRotation(SELECTABLE_MIRROR_ANGLE)];
    
    return path;
}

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