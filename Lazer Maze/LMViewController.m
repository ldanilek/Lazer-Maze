//
//  LMViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMViewController.h"
#import "LMGame.h"
#import "LMObject.h"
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
    self.infoView=nil;
}

- (IBAction)tapOnView:(UITapGestureRecognizer *)tap {
    UIView *view = tap.view;
    CGPoint point = [tap locationInView:view];
    LMLocation location = [self locationOfPoint:point];
    LMObject *objectTapped;
    for (LMLazer *lazer in [self.game lazers]) {
        if (lazer.location.horizontalIndex==location.horizontalIndex&&lazer.location.verticalIndex==location.verticalIndex) {
            objectTapped=lazer;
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
    self.gameView.objects=[self.game allObjects];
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

#define MIRROR_LENGTH 20.0

- (CGPoint)object:(LMObject *)object touchedByBeam:(LMGBeamSegment)beam {
    CGFloat unitWidth = self.gameView.bounds.size.width/WIDTH;
    CGFloat unitHeight = self.gameView.bounds.size.height/HEIGHT;
    if ([object isKindOfClass:[LMWallSegment class]]) {
        CGFloat x = unitWidth*object.location.horizontalIndex;
        CGFloat y = unitHeight*object.location.verticalIndex;
        if (object.orientation==OrientationBottom) y+=unitHeight;
        if (object.orientation==OrientationRight) x+=unitWidth;
        CGPoint start = CGPointMake(x, y);
        x = unitWidth*(object.location.horizontalIndex+1);
        y = unitHeight*(object.location.verticalIndex+1);
        if (object.orientation==OrientationTop) y-=unitHeight;
        if (object.orientation==OrientationLeft) x-=unitWidth;
        CGPoint end = CGPointMake(x, y);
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

- (UIBezierPath *)beamPathForLazer:(LMLazer *)lazer center:(CGPoint)center startAngle:(CGFloat)startAngle {
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:center];
    double beamPower = 0;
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
    while (beamPower>=0) {
        CGPoint currentPoint = [path currentPoint];
        CGPoint endPoint = currentPoint;
        CGPoint point;
        LMObject *objectTouched;
        while (!(objectTouched = [self objectTouchedByBeam:beamSegmentMake(currentPoint, endPoint) atPoint:&point])&&beamPower>=0) {
            CGPoint beforeMove = endPoint;
            endPoint.y+=10*sinf(angle);
            endPoint.x+=10*cosf(angle);
            double distance = sqrt(pow(endPoint.x-beforeMove.x,2)+pow(endPoint.y-beforeMove.y, 2));
            double powerReduction = distance*.3;
            beamPower-=powerReduction;
            point=endPoint;
            if (!CGRectContainsPoint(self.gameView.bounds, point)) break;
        }
        [path addLineToPoint:point];
        if (!CGRectContainsPoint(self.gameView.bounds, point)) return path;
        
        CGFloat objectAngle = [objectTouched reflectingAngle];
        CGFloat difference = angle-objectAngle;
        angle = objectAngle-difference;
        
        if (objectTouched) {
            endPoint=point;
            if (beamPower>=0) {
                CGPoint beforeMove = endPoint;
                endPoint.y+=sinf(angle);
                endPoint.x+=cosf(angle);
                double distance = sqrt(pow(endPoint.x-beforeMove.x,2)+pow(endPoint.y-beforeMove.y, 2));
                double powerReduction = distance*.3;
                [path addLineToPoint:endPoint];
                beamPower-=powerReduction;
                point=endPoint;
            }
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
            
            //lazer.angle+=.02;
        } else if ([object isMemberOfClass:[LMMirror class]]) {
            LMMirror *mirror = object;
            CGFloat centerX=unitWidth*(mirror.location.horizontalIndex+.5);
            CGFloat centerY=unitHeight*(mirror.location.verticalIndex+.5);
            path = [UIBezierPath bezierPath];
            [path moveToPoint:CGPointMake(-.5*MIRROR_LENGTH, 0)];
            [path addLineToPoint:CGPointMake(.5*MIRROR_LENGTH, 0)];
            CGAffineTransform rotation;
            if (mirror.orientation==OrientationDiagonalBottomToTop) {
                rotation = CGAffineTransformMakeRotation(mirror.angle);
            } else {
                rotation = CGAffineTransformMakeRotation(mirror.angle);
            }
            [path applyTransform:rotation];
            [path applyTransform:CGAffineTransformMakeTranslation(centerX, centerY)];
            
            mirror.angle+=.01;
        }
    }
    return path;
}



@end
