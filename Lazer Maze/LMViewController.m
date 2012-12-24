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

#define WIDTH 10
#define HEIGHT 10

@interface LMViewController () <InterpreterProtocol>

@property (strong, nonatomic) LMGame *game;
@property (weak, nonatomic) IBOutlet LMView *gameView;
@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet UILabel *typeLabel;

@end

@implementation LMViewController

- (LMLocation)locationOfPoint:(CGPoint)point {
    LMLocation location;
    CGFloat unitWidth = self.gameView.bounds.size.width/WIDTH;
    CGFloat unitHeight = self.gameView.bounds.size.height/HEIGHT;
    location.horizontalIndex=point.x/unitWidth;
    location.verticalIndex=point.y/unitHeight;
    return location;
}

- (void)displayInfoForObject:(LMObject *)objectTapped {
    self.game.selectedObject=objectTapped;
    NSString *type = NSStringFromClass([objectTapped class]);
    NSString *color = NSStringFromColor(objectTapped.color);
    type = [type stringByReplacingOccurrencesOfString:@"LM" withString:[color stringByAppendingString:@" "]];
    self.typeLabel.text = type;
}

- (IBAction)tapOnView:(UITapGestureRecognizer *)tap {
    UIView *view = tap.view;
    CGPoint point = [tap locationInView:view];
    LMLocation location = [self locationOfPoint:point];
    LMObject *objectTapped;
    for (LMObject *object in [[self.game lazers] setByAddingObjectsFromSet:self.game.mirrors]) {
        if (object.location.horizontalIndex==location.horizontalIndex&&object.location.verticalIndex==location.verticalIndex) {
            objectTapped=object;
        }
    }
    
    [self displayInfoForObject:objectTapped];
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



- (void)viewDidLoad
{
    self.view.backgroundColor=[UIColor blackColor];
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
                color=[UIColor blueColor];
                break;
                
            case ColorClear:
                color=[UIColor clearColor];
                break;
                
            case ColorGray:
                color=[UIColor darkGrayColor];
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

#define MIRROR_LENGTH 26.0

#define ADDED_WALL_LENGTH_TO_BOUNCE 0
- (CGPoint)object:(LMObject *)object touchedByBeam:(LMGBeamSegment)beam {
    CGFloat unitWidth = self.gameView.bounds.size.width/WIDTH;
    CGFloat unitHeight = self.gameView.bounds.size.height/HEIGHT;
    if ([object isKindOfClass:[LMWallSegment class]]) {
        CGPoint start;
        CGPoint end;
        CGFloat x = unitWidth*object.location.horizontalIndex;
        CGFloat y = unitHeight*object.location.verticalIndex;
        if (object.orientation==OrientationBottom) {
            start= CGPointMake(x-ADDED_WALL_LENGTH_TO_BOUNCE, y+unitHeight);
            end = CGPointMake(x+unitWidth+ADDED_WALL_LENGTH_TO_BOUNCE, y+unitHeight);
        } else if (object.orientation==OrientationTop) {
            start = CGPointMake(x-ADDED_WALL_LENGTH_TO_BOUNCE, y);
            end=CGPointMake(x+unitWidth+ADDED_WALL_LENGTH_TO_BOUNCE, y);
        } else if (object.orientation==OrientationRight) {
            start = CGPointMake(x+unitWidth, y-ADDED_WALL_LENGTH_TO_BOUNCE);
            end = CGPointMake(x+unitWidth, y+unitHeight+ADDED_WALL_LENGTH_TO_BOUNCE);
        } else if (object.orientation==OrientationLeft) {
            start = CGPointMake(x, y-ADDED_WALL_LENGTH_TO_BOUNCE);
            end = CGPointMake(x, y+unitHeight+ADDED_WALL_LENGTH_TO_BOUNCE);
        }
        CGPoint beamStart = beam.start;
        CGPoint beamEnd = beam.end;
        
        return intersectionOfSegments(start, end, beamStart, beamEnd);
    }
    if ([object isKindOfClass:[LMMirror class]]) {
        LMMirror *mirror = (LMMirror *)object;
        CGPoint centerOfMirror = CGPointMake(unitWidth*(object.location.horizontalIndex+.5), unitHeight*(object.location.verticalIndex+.5));
        
        double angle = mirror.angle;
        double xDifference = MIRROR_LENGTH/2*cos(angle);
        double yDifference = MIRROR_LENGTH/2*sin(angle);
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
    for (LMObject *object in [self.game allObjects]) {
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

- (void)object:(LMObject *)object wasTouchedByBeamOfColor:(LMColor)color {
    if ((object.color==ColorWhite)||(object.color==color)) {
        return;
    } else {
        if (color==ColorRed) {//beam does nothing
            return;
        } else if (color==ColorYellow) {//beam destroys red stuff
            if (object.color==ColorRed) {
                [self destroyObject:object];
            }
        } else if (color==ColorBlue) {//destroys red and yellow stuff
            if (object.color==ColorYellow||object.color==ColorRed) {
                [self destroyObject:object];
            }
        }
    }
}

- (UIBezierPath *)beamPathForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:center];
    __block double beamPower = 0;
    switch (lazer.color) {
        case ColorBlue:
            beamPower=100;
            break;
            
        case ColorYellow:
            beamPower=75;
            break;
            
        case ColorRed:
            beamPower=50;
            break;
            
        default:
            NSLog(@"No Such Color");
            abort();
    }
    CGFloat angle = startAngle;
    LMColor lazerColor = lazer.color;
    while (beamPower>=0) {
        CGPoint currentPoint = [path currentPoint];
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
                if ((colorOfTouchedObject!=ColorWhite)&&(colorOfTouchedObject!=lazerColor)) {//don't bounce, stop here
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
            double powerReduction = distance*.3;
            beamPower-=powerReduction;
            point=endPoint;
            if (!CGRectContainsPoint(self.gameView.bounds, point)) break;
        } while (keepGoing(&objectTouched, &point, currentPoint, endPoint));
        [path addLineToPoint:point];
        if (!CGRectContainsPoint(self.gameView.bounds, point)) return path;
        
        CGFloat objectAngle = [objectTouched reflectingAngle];
        CGFloat difference = angle-objectAngle;
        angle = objectAngle-difference;
        
        if (objectTouched) {
            point.y+=sinf(angle)/4;
            point.x+=cosf(angle)/4;
            [path addLineToPoint:point];
        }
    }
    return path;
}

static CGPoint centerOfRect(CGRect rect) {
    return CGPointMake(rect.origin.x+rect.size.width/2, rect.origin.y+rect.size.height/2);
}

- (UIBezierPath *)pathForObject:(id)object {
    UIBezierPath *path;
    if ([object isKindOfClass:[LMObject class]]) {
#define WALL_THICKNESS 4
#define LAZER_THICKNESS 10
#define LAZER_PROTRUSION 3
        CGFloat unitWidth = self.gameView.bounds.size.width/WIDTH;
        CGFloat unitHeight = self.gameView.bounds.size.height/HEIGHT;
        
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
            CGPoint center;
            
            center.x=unitWidth*(lazer.location.horizontalIndex+.5);
            center.y=unitHeight*(lazer.location.verticalIndex+.5);
            CGFloat radius = MIN(unitWidth, unitHeight)*.34;
            path=[UIBezierPath bezierPathWithArcCenter:CGPointZero radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
            
            CGRect rect;//on the right, transform from there
            rect.size.height = LAZER_THICKNESS;
            rect.size.width=LAZER_PROTRUSION+radius;
            rect.origin.x=0;
            rect.origin.y=LAZER_THICKNESS/-2.0;
            
            [path appendPath:[UIBezierPath bezierPathWithRect:rect]];
            
            CGAffineTransform transform = CGAffineTransformMakeRotation(lazer.angle);
            [path applyTransform:transform];
            transform = CGAffineTransformMakeTranslation(center.x, center.y);
            [path applyTransform:transform];
            
            [path appendPath:[self beamPathForLazer:lazer center:center startAngle:lazer.angle]];
            
            lazer.angle+=.01;
        } else if ([object isMemberOfClass:[LMMirror class]]) {
#define MIRROR_WIDTH 3.0
            LMMirror *mirror = object;
            CGFloat centerX=unitWidth*(mirror.location.horizontalIndex+.5);
            CGFloat centerY=unitHeight*(mirror.location.verticalIndex+.5);
            CGRect mirrorRect = CGRectMake(-.5*MIRROR_LENGTH, MIRROR_WIDTH/-2, MIRROR_LENGTH, MIRROR_WIDTH);
            path = [UIBezierPath bezierPathWithRect:mirrorRect];
            [path applyTransform:CGAffineTransformMakeRotation(mirror.angle)];
            [path applyTransform:CGAffineTransformMakeTranslation(centerX, centerY)];
            
            //mirror.angle+=.015;
        }
    }
    return path;
}

- (NSDictionary *)pathColors {
    NSSet *objects = [self.game allObjects];
    NSMutableDictionary *pathColors = [NSMutableDictionary dictionaryWithCapacity:objects.count];
    for (LMObject *object in objects) {
        UIBezierPath *path = [self pathForObject:object];
        UIColor *color = [self colorForObject:object];
        [pathColors setObject:color forKey:path];
    }
    return [pathColors copy];
}

@end
