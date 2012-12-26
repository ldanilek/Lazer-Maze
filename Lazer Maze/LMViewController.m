//
//  LMViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMViewController.h"
#import "LMGame.h"
#import "LMView.h"
#import "LMMirror.h"
#import "LMObjectPickerView.h"

typedef struct {
    CGPoint start;
    CGPoint end;
}LMGBeamSegment;

static LMGBeamSegment beamSegmentMake(CGPoint start, CGPoint end) {
    LMGBeamSegment segment;
    segment.start=start;
    segment.end=end;
    return segment;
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

@interface LMViewController () <InterpreterProtocol, LMObjectPickerDelegate>

@property (strong, nonatomic) LMGame *game;
@property (weak, nonatomic) IBOutlet LMView *gameView;
@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet LMObjectPickerView *objectPickerView;
@property (weak, nonatomic) IBOutlet UILabel *typeLabel;
@property (weak, nonatomic) IBOutlet UISlider *angleSlider;

@property (weak, nonatomic) IBOutlet UIButton *upButton;
@property (weak, nonatomic) IBOutlet UIButton *downButton;
@property (weak, nonatomic) IBOutlet UIButton *leftButton;
@property (weak, nonatomic) IBOutlet UIButton *rightButton;

@property (nonatomic) BOOL showingInfo;
@property (nonatomic) BOOL movingObject;

@property (nonatomic) CGPoint firstTouch;

@end

@implementation LMViewController

- (int)width {
    return 10;
}

- (int)height {
    return 10;
}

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

- (IBAction)selectedColorChanged:(UISegmentedControl *)segmentedControl {
    NSString *colorName = [segmentedControl titleForSegmentAtIndex:[segmentedControl selectedSegmentIndex]];
    UIColor *color;
    if ([colorName isEqualToString:@"Red"]) {
        color = [UIColor redColor];
    } else if ([colorName isEqualToString:@"Yellow"]) {
        color = [UIColor yellowColor];
    } else if ([colorName isEqualToString:@"Blue"]) {
        color = [UIColor blueColor];
    } else if ([colorName isEqualToString:@"White"]) {
        color = [UIColor whiteColor];
    }else {
        abort();
    }
    self.objectPickerView.color=color;
}

- (LMLocation)locationOfPoint:(CGPoint)point {
    LMLocation location;
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    location.horizontalIndex=point.x/unitWidth;
    location.verticalIndex=point.y/unitHeight;
    return location;
}

- (void)displayInfoForSelectedObject {
    LMObject <LMSelectableObject> *selectedObject = self.game.selectedObject;
    if (selectedObject) {
        NSString *type = NSStringFromClass([selectedObject class]);
        NSString *color = NSStringFromColor(selectedObject.color);
        type = [type stringByReplacingOccurrencesOfString:@"LM" withString:[color stringByAppendingString:@" "]];
        self.typeLabel.text = type;
        
        LMLocation location = selectedObject.location;
        //do something to d-pad to signify if at edge
        self.leftButton.hidden=(location.horizontalIndex==0);
        self.rightButton.hidden=(location.horizontalIndex==9);
        self.upButton.hidden=(location.verticalIndex==0);
        self.downButton.hidden=(location.verticalIndex==9);
        
        if ([selectedObject respondsToSelector:@selector(angle)]) {
            if ([selectedObject respondsToSelector:@selector(period)]) {
                double period = [selectedObject period];
                double maxAngleInDegrees = period*180/M_PI;
                self.angleSlider.maximumValue=maxAngleInDegrees;
            }
            
            self.angleSlider.hidden=NO;
            double angle = [selectedObject angle];
            
            angle*=180/M_PI;
            
            self.angleSlider.value=angle;
            self.angleSlider.userInteractionEnabled=[selectedObject respondsToSelector:@selector(setAngle:)];
        } else {
            self.angleSlider.hidden=YES;
        }
        
        [self showInfoViewAnimated:YES];
    } else {
        [self hideInfoViewAnimated:YES];
    }
    [self.gameView update];
}

- (IBAction)angleSliderValueChanged:(UISlider *)sender {
    if ([sender isEqual:self.angleSlider]) {
        double value = [sender value];
        value*=M_PI/180;
        
        [self.game changeAngleTo:value];
    }
}

- (IBAction)rotationGesture:(UIRotationGestureRecognizer *)rotation {
    LMObject <LMSelectableObject> *object = self.game.selectedObject;
    if ([object respondsToSelector:@selector(setAngle:)]) {
        double oldAngle = object.angle;
        object.angle=object.angle+rotation.rotation;
        rotation.rotation-=(object.angle-oldAngle);//decreases rotation by amount angle increased.
        //this is because angle rounds to one of the 4 cardinal directions if close enough,
        //This way it's easy to get a rotation started again past a cardinal direction, but it's still easy to stop at a cardinal direction.
    }
}

- (LMObject <LMSelectableObject> *)selectableObjectAtLocation:(LMLocation)location {
    LMObject <LMSelectableObject> *objectTapped;
    for (LMObject <LMSelectableObject> *object in [[[self.game allObjects] set] objectsPassingTest:^BOOL(id obj, BOOL *stop) {
        return [obj conformsToProtocol:@protocol(LMSelectableObject)];
    }]) {
        if (object.location.horizontalIndex==location.horizontalIndex&&object.location.verticalIndex==location.verticalIndex) {
            objectTapped=object;
        }
    }
    return objectTapped;
}

- (IBAction)tapOnView:(UITapGestureRecognizer *)tap {
    UIView *view = tap.view;
    CGPoint point = [tap locationInView:view];
    LMLocation location = [self locationOfPoint:point];
    self.game.selectedObject=[self selectableObjectAtLocation:location];
}

- (CGPoint)centerPointForObjectAtLocation:(LMLocation)location {
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    CGFloat centerX=unitWidth*(location.horizontalIndex+.5);
    CGFloat centerY=unitHeight*(location.verticalIndex+.5);
    return CGPointMake(centerX, centerY);
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    CGPoint point = [[touches anyObject] locationInView:self.gameView];
    self.firstTouch=point;
    [super touchesBegan:touches withEvent:event];
}

- (void)pan:(UIPanGestureRecognizer *)pan {
    self.movingObject=YES;
    [self panOnGameView:pan];
}

- (IBAction)panOnGameView:(UIPanGestureRecognizer *)pan {
    if (pan.state==UIGestureRecognizerStateBegan) {
        LMLocation startLocation = [self locationOfPoint:self.firstTouch];
        LMObject <LMSelectableObject> *objectAtPoint = [self selectableObjectAtLocation:startLocation];
        self.game.selectedObject=objectAtPoint;
        if ([objectAtPoint respondsToSelector:@selector(centerPoint)]) {
            self.movingObject=YES;
            objectAtPoint.centerPoint=[pan locationInView:self.gameView];
        }
    } else if (pan.state==UIGestureRecognizerStateChanged) {
        if ([self.game.selectedObject respondsToSelector:@selector(setCenterPoint:)]) {
            CGPoint translation = [pan translationInView:pan.view];
            CGPoint currentPoint = self.game.selectedObject.centerPoint;
            CGPoint newPoint = CGPointMake(currentPoint.x+translation.x, currentPoint.y+translation.y);
            if (newPoint.y>self.gameView.bounds.size.height) {
                [self.game destroyObject:self.game.selectedObject];
            }
            self.game.selectedObject.centerPoint=newPoint;
        }
    } else if (pan.state==UIGestureRecognizerStateEnded) {
        self.movingObject=NO;
        if ([self.game.selectedObject respondsToSelector:@selector(centerPoint)]) {
            self.game.selectedObject.location = [self locationOfPoint:self.game.selectedObject.centerPoint];
        }
        
    }
    [pan setTranslation:CGPointZero inView:pan.view];
    [self.gameView update];
}

- (IBAction)dPadButtonPressed:(UIButton *)button {
    LMLocation location = self.game.selectedObject.location;
    if ([button isEqual:self.upButton]) {
        location.verticalIndex--;
    } else if ([button isEqual:self.downButton]) {
        location.verticalIndex++;
    } else if ([button isEqual:self.rightButton]) {
        location.horizontalIndex++;
    } else if ([button isEqual:self.leftButton]) {
        location.horizontalIndex--;
    }
    
    self.game.selectedObject.location=location;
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
        frame.origin.y+=height;
        void(^hide)(void) = ^(void) {
            self.infoView.frame=frame;
        };
        [UIView animateWithDuration:INFO_SLIDE_DURATION*animated animations:hide];
    }
    
    self.showingInfo=NO;
}

- (void)showInfoViewAnimated:(BOOL)animated {
    if (!self.showingInfo) {
        CGRect frame = self.infoView.frame;
        CGFloat height = frame.size.height;
        frame.origin.y-=height;
        void(^show)(void) = ^(void) {
            self.infoView.frame=frame;
        };
        [UIView animateWithDuration:INFO_SLIDE_DURATION*animated animations:show];
    }
    
    self.showingInfo=YES;
}

- (void)viewDidLayoutSubviews {
    
    [super viewDidLayoutSubviews];
}

- (void)viewDidAppear:(BOOL)animated {
    [self hideInfoViewAnimated:NO];//doesn't work in willappear, called to often in didlayoutsubviews
    [super viewDidAppear:animated];
}

- (void)viewWillAppear:(BOOL)animated {
    
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
    self.view.backgroundColor=[UIColor blackColor];
    self.gameView.backgroundColor=[UIColor clearColor];
    
    CGFloat totalWidth = self.view.bounds.size.width;
    double ratioHeightToWidth = ((double)[self height])/[self width];//height/width
    CGFloat gameViewHeight = totalWidth*ratioHeightToWidth;
    self.gameView.frame=CGRectMake(0, 0, totalWidth, gameViewHeight);
    CGFloat totalHeight = self.view.bounds.size.height;
    self.infoView.frame = CGRectMake(0, gameViewHeight, totalWidth, totalHeight-gameViewHeight);
    self.objectPickerView.frame = CGRectMake(100, gameViewHeight, totalWidth, totalHeight-gameViewHeight);
    
    self.infoView.backgroundColor=[UIColor blackColor];
    self.showingInfo=YES;//will hide
    self.typeLabel.text=[NSString string];

    self.angleSlider.maximumValue=360;
    
    self.downButton.transform=CGAffineTransformMakeRotation(M_PI);
    self.leftButton.transform=CGAffineTransformMakeRotation(3*M_PI/2);
    self.rightButton.transform=CGAffineTransformMakeRotation(M_PI/2);
    CGFloat centerY = (self.upButton.frame.origin.y+(self.downButton.frame.origin.y+self.downButton.frame.size.height))/2;//line up vertically
    self.rightButton.center=CGPointMake(self.rightButton.center.x, centerY);
    ;
    CGFloat xCenterUp = self.upButton.center.x;
    CGFloat distanceFromRightButtonToCenter = self.rightButton.center.x-xCenterUp;
    self.leftButton.center=CGPointMake(xCenterUp-distanceFromRightButtonToCenter, centerY);
    self.downButton.center=CGPointMake(xCenterUp, self.downButton.center.y);
    
    self.objectPickerView.delegate=self;
    [self.gameView update];
    [self.objectPickerView load];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(displayInfoForSelectedObject) name:LMSelectedObjectDidUpdateNotification object:self.game];
    [super viewDidLoad];
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}








#pragma mark - Interpreter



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
                
            default:
                NSLog(@"No Such Color");
                abort();
        }
    }
    return color;
}

static CGPoint intersectionOfVerticalSegmentAndOther(CGPoint a, CGPoint b, CGPoint c, CGPoint d) {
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
    if (a.x==b.x) {//segment1 is vertical
        if (c.x==d.x) return CGPointZero;//both vertical, parallel
        return intersectionOfVerticalSegmentAndOther(a, b, c, d);
    }
    if (c.x==d.x) {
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

- (CGPoint)centerOfObject:(LMObject *)object {
    if (self.movingObject) {
        if ([object isEqual:self.game.selectedObject]) {
            if ([object respondsToSelector:@selector(centerPoint)]) {
                return self.game.selectedObject.centerPoint;
            }
        }
    }
    
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    CGPoint center = CGPointMake(unitWidth*(object.location.horizontalIndex+.5), unitHeight*(object.location.verticalIndex+.5));
    return center;
}

#define MIRROR_LENGTH 26.0
#define IPAD_MIRROR_LENGTH 53.0

- (CGPoint)object:(LMObject *)object touchedByBeam:(LMGBeamSegment)beam {
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    if ([object isKindOfClass:[LMWallSegment class]]) {
        CGPoint start;
        CGPoint end;
        CGFloat x = unitWidth*object.location.horizontalIndex;
        CGFloat y = unitHeight*object.location.verticalIndex;
        if (object.orientation==OrientationBottom) {
            start= CGPointMake(x, y+unitHeight);
            end = CGPointMake(x+unitWidth, y+unitHeight);
        } else if (object.orientation==OrientationTop) {
            start = CGPointMake(x, y);
            end=CGPointMake(x+unitWidth, y);
        } else if (object.orientation==OrientationRight) {
            start = CGPointMake(x+unitWidth, y);
            end = CGPointMake(x+unitWidth, y+unitHeight);
        } else if (object.orientation==OrientationLeft) {
            start = CGPointMake(x, y);
            end = CGPointMake(x, y+unitHeight);
        }
        CGPoint beamStart = beam.start;
        CGPoint beamEnd = beam.end;
        
        return intersectionOfSegments(start, end, beamStart, beamEnd);
    }
    if ([object isKindOfClass:[LMMirror class]]) {
        LMMirror *mirror = (LMMirror *)object;
        CGPoint centerOfMirror = [self centerOfObject:mirror];
        
        double angle = mirror.angle;
        double mirrorLength = MIRROR_LENGTH;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            mirrorLength=IPAD_MIRROR_LENGTH;
        }
        double xDifference = mirrorLength/2*cos(angle);
        double yDifference = mirrorLength/2*sin(angle);
        CGPoint start = CGPointMake(centerOfMirror.x+xDifference, centerOfMirror.y+yDifference);
        CGPoint end = CGPointMake(centerOfMirror.x-xDifference, centerOfMirror.y-yDifference);
        
        CGPoint beamStart = beam.start;
        CGPoint beamEnd = beam.end;
        
        return intersectionOfSegments(start, end, beamStart, beamEnd);
    }
    if ([object isKindOfClass:[LMLazer class]]) {
        return CGPointZero;
    }
    return CGPointZero;
}

- (LMObject *)objectTouchedByBeam:(LMGBeamSegment)beam atPoint:(CGPoint *)outputPoint {
    LMObject *touched;
    NSOrderedSet *allObjects = [self.game allObjects];
    for (LMObject *object in allObjects) {
        CGPoint point = [self object:object touchedByBeam:beam];
        if (point.x||point.y) {
            touched=object;
            *outputPoint=point;
        }
    }
    return touched;
}

- (void)destroyObject:(LMObject *)object {
    [self.game destroyObject:object];
}

- (BOOL)color:(LMColor)color bounceOffColor:(LMColor)objectColor {
    return color==objectColor||(objectColor==ColorLightGray)||(objectColor==ColorWhite);
}

- (void)object:(LMObject *)object wasTouchedByBeamOfColor:(LMColor)color {
    if ([self color:color bounceOffColor:object.color]) {
        return;
    } else {
        if (color==ColorRed) {//beam does nothing
            return;
        } else if (color==ColorYellow) {//beam does nothing (not powerful)
            return;
        } else if (color==ColorBlue) {//destroys red and yellow stuff
            if (object.color==ColorYellow||object.color==ColorRed) {
                [self destroyObject:object];
                [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                    [self.gameView update];
                }];
            }
        }
    }
}

- (UIBezierPath *)beamPathForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {
    NSArray *points = [self pointListForLazer:lazer center:center startAngle:startAngle];
    
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:[(LMPoint *)[points objectAtIndex:0] point]];
    points = [points subarrayWithRange:NSMakeRange(1, points.count-1)];
    for (LMPoint *lmPoint in points) {
        CGPoint point = lmPoint.point;
        [path addLineToPoint:point];
    }
    for (LMPoint *lmPoint in [points reverseObjectEnumerator]) {
        CGPoint point = lmPoint.point;
        [path addLineToPoint:point];
    }
    return path;
}

- (NSArray *)pointListForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {//returns nsarray of lmpoints
    NSMutableArray *list = [NSMutableArray array];
    [list addObject:[LMPoint point:center]];
    //[path moveToPoint:center];
    __block double beamPower = 0;
    switch (lazer.color) {
        case ColorBlue:
            beamPower=11;
            break;
            
        case ColorYellow:
            beamPower=8;
            break;
            
        case ColorRed:
            beamPower=5;
            break;
            
        default:
            NSLog(@"No Such Color");
            abort();
    }
    beamPower*=[self unitWidth];
    CGFloat angle = startAngle;
    LMColor lazerColor = lazer.color;
    while (beamPower>=0) {
        CGPoint currentPoint = [(LMPoint *)[list lastObject] point];
        CGPoint endPoint = currentPoint;
        CGPoint point;
        LMObject *objectTouched;
        BOOL(^keepGoing)(LMObject **, CGPoint *, CGPoint, CGPoint) = ^(LMObject **touched, CGPoint *intersection, CGPoint start, CGPoint end) {
            BOOL stillHavePower = beamPower>=0;
            LMObject *object = [self objectTouchedByBeam:beamSegmentMake(start, end) atPoint:intersection];
            //BOOL objectWasTouched = (BOOL)object;//wtf this doesn't work?
            BOOL objectWasTouched = [object shouldDisplay];
            BOOL continueBeaming = stillHavePower&&!objectWasTouched;
            if (objectWasTouched) {
                LMColor colorOfTouchedObject = object.color;
                if (![self color:lazerColor bounceOffColor:colorOfTouchedObject]) {//don't bounce, stop here
                    beamPower=(-1);
                }
                [self object:object wasTouchedByBeamOfColor:lazerColor];
            }
            
            *touched = object;
            
            return continueBeaming;
        };
        do {
            double yChange = sinf(angle);
            double xChange = cosf(angle);
            endPoint.y+=yChange;
            endPoint.x+=xChange;
            double distance = sqrt(pow(xChange,2)+pow(yChange, 2));
            double powerReduction = distance;
            beamPower-=powerReduction;
            point=endPoint;
            if (!CGRectContainsPoint(self.gameView.bounds, point)) break;
        } while (keepGoing(&objectTouched, &point, currentPoint, endPoint));
        //[path addLineToPoint:point];
        [list addObject:[LMPoint point:point]];
        if (!CGRectContainsPoint(self.gameView.bounds, point)) return [list copy];
        
        CGFloat objectAngle = [objectTouched reflectingAngle];
        CGFloat difference = angle-objectAngle;
        angle = objectAngle-difference;
        
        if (objectTouched) {
            point.y+=sinf(angle)/4;
            point.x+=cosf(angle)/4;
            //[path addLineToPoint:point];
            [list addObject:[LMPoint point:point]];
        }
    }
    return [list copy];
}

static CGPoint centerOfRect(CGRect rect) {
    return CGPointMake(rect.origin.x+rect.size.width/2, rect.origin.y+rect.size.height/2);
}

- (UIBezierPath *)pathForObject:(id)object {
    UIBezierPath *path;
    if ([object isKindOfClass:[LMObject class]]) {
#define WALL_THICKNESS 3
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
            } else {
                height = unitHeight;
                width=WALL_THICKNESS;
                x-=WALL_THICKNESS/2.0;
                if (wall.orientation==OrientationRight) x+=unitWidth;
            }
            
            CGRect rect = CGRectMake(x, y, width, height);
            path=[UIBezierPath bezierPathWithRect:rect];
        } else if ([object isMemberOfClass:[LMLazer class]]) {
            LMLazer *lazer = object;
            CGPoint center = [self centerOfObject:lazer];
            path = [self pathForType:SelectableLazer];
            CGAffineTransform transform = CGAffineTransformMakeRotation(lazer.angle);
            [path applyTransform:transform];
            transform = CGAffineTransformMakeTranslation(center.x, center.y);
            [path applyTransform:transform];
            
            [path appendPath:[self beamPathForLazer:lazer center:center startAngle:lazer.angle]];
            
            //lazer.angle+=.01;
        } else if ([object isMemberOfClass:[LMMirror class]]) {
#define SELECTABLE_MIRROR_ANGLE (M_PI/4)
            
            LMMirror *mirror = object;
            CGPoint center = [self centerOfObject:mirror];
            path = [self pathForType:SelectableMirror];
            [path applyTransform:CGAffineTransformMakeRotation(-1*SELECTABLE_MIRROR_ANGLE)];
            [path applyTransform:CGAffineTransformMakeRotation(mirror.angle)];
            [path applyTransform:CGAffineTransformMakeTranslation(center.x, center.y)];
            
            //mirror.angle+=.015;
        }
    }
    return path;
}

- (NSArray *)gridPaths {
    CGFloat unitWidth = [self unitWidth];
    CGFloat unitHeight = [self unitHeight];
    NSMutableSet *mutablePaths = [NSMutableSet set];
    for (int n=1; n<10; n++) {
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:CGPointMake(n*unitWidth, 0)];
        [path addLineToPoint:CGPointMake(n*unitWidth, self.gameView.bounds.size.height)];
        [mutablePaths addObject:path];
    }
    for (int n=1; n<10; n++) {
        UIBezierPath *path = [UIBezierPath bezierPath];
        [path moveToPoint:CGPointMake(0, n*unitHeight)];
        [path addLineToPoint:CGPointMake(self.gameView.bounds.size.width, n*unitHeight)];
        [mutablePaths addObject:path];
    }
    return [mutablePaths copy];
}

- (NSArray *)pathColors {//array of two arrays, one paths, other colors
    NSOrderedSet *objects = [self.game allObjects];
    NSMutableArray *paths = [NSMutableArray arrayWithCapacity:objects.count];
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:objects.count];
    
    for (UIBezierPath *path in [self gridPaths]) {
        [colors addObject:[UIColor darkGrayColor]];
        [paths addObject:path];
    }
    
    for (LMObject *object in objects) {
        UIBezierPath *path = [self pathForObject:object];
        UIColor *color = [self colorForObject:object];
        [paths addObject:path];
        [colors addObject:color];
    }
    
    return @[[paths copy], [colors copy]];
}


#pragma mark - Selectable Object Delegate

- (UIBezierPath *)pathForType:(SelectableObjectType)type {
    CGFloat unitHeight = [self unitHeight];
    CGFloat unitWidth = [self unitWidth];
    UIBezierPath *path;
    if (type==SelectableLazer) {
#define LAZER_THICKNESS 6
#define IPAD_LAZER_THICKNESS 10
#define LAZER_PROTRUSION 4
#define IPAD_LAZER_PROTRUSION 10
#define LAZER_RADIUS .2
        CGFloat radius = MIN(unitWidth, unitHeight)*LAZER_RADIUS;
        path=[UIBezierPath bezierPathWithArcCenter:CGPointZero radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
        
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
        
        
    } else if (type==SelectableMirror) {
#define MIRROR_WIDTH 3.0
        double mirrorLength = MIRROR_LENGTH;
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            mirrorLength = IPAD_MIRROR_LENGTH;
        }
        CGRect mirrorRect = CGRectMake(-.5*mirrorLength, MIRROR_WIDTH/-2, mirrorLength, MIRROR_WIDTH);
        path = [UIBezierPath bezierPathWithRect:mirrorRect];
        [path applyTransform:CGAffineTransformMakeRotation(SELECTABLE_MIRROR_ANGLE)];
        
    }
    return path;
}

- (CGPoint)centerForXIndex:(unsigned int)index {
    LMLocation location;
    location.verticalIndex=0;
    location.horizontalIndex=index;
    return [self centerPointForObjectAtLocation:location];
}

- (unsigned int)indexForPoint:(CGPoint)point {
    LMLocation location = [self locationOfPoint:point];
    return location.horizontalIndex;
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
    }
    abort();
}

- (LMObject <LMSelectableObject> *)newObjectAtPoint:(CGPoint)point {
    LMObject <LMSelectableObject> *object;
    LMLocation location = [self locationOfPoint:point];
    LMColor color = [self colorForColor:self.objectPickerView.color];
    switch (self.objectPickerView.selectedType) {
        case SelectableLazer:
            object = [[LMLazer alloc] initWithLocationX:location.horizontalIndex y:location.verticalIndex atOrientation:OrientationRight withColor:color];
            break;
            
        case SelectableMirror:
            object = [[LMMirror alloc] initWithLocationX:location.horizontalIndex y:location.verticalIndex atOrientation:OrientationDiagonalTopToBottom withColor:color];
            break;
            
        default:
            abort();
    }
    return object;
}

- (void)object:(SelectableObjectType)type createAtPoint:(CGPoint)centerPoint {
    CGPoint center = [self.gameView convertPoint:centerPoint fromView:self.objectPickerView];
    LMObject <LMSelectableObject> *object = [self newObjectAtPoint:center];
    object.centerPoint=center;
    [self.game createObject:object];
    self.game.selectedObject=object;
    [self.gameView update];
}

@end