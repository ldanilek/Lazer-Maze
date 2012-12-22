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
@property (weak, nonatomic) LMView *gameView;

@end

@implementation LMViewController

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

- (CGPoint)object:(LMObject *)object touchedByBeam:(LMGBeamSegment)beam {
    if ([object isKindOfClass:[LMWallSegment class]]) {
        CGFloat unitWidth = self.gameView.bounds.size.width/WIDTH;
        CGFloat unitHeight = self.gameView.bounds.size.height/HEIGHT;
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
        BOOL vertical = start.x==end.x;
        if (vertical) {//vertical wall
            CGFloat min = start.y;
            CGFloat max = end.y;
            CGFloat x = start.x;
            CGFloat beamMinX = MIN(beamEnd.x, beamStart.x);
            CGFloat beamMaxX = MAX(beamEnd.x, beamStart.x);
            BOOL xDomainIntersection = x>=beamMinX && x<=beamMaxX;
            if (!xDomainIntersection) {
                return CGPointZero;
            }
            double(^y)(double) = ^(double x) {
                //y-y1=m(x-x1)
                double slope = (beamEnd.y-beamStart.y)/(beamEnd.x-beamStart.x);
                double intercept = beamStart.y-beamStart.x*slope;
                return slope*x+intercept;
            };
            CGFloat intercept = y(x);
            if (intercept>=min && intercept<=max) {
                return CGPointMake(x, intercept);
            }
        } else {
            CGFloat min = start.x;
            CGFloat max = end.x;
            CGFloat y = start.y;
            CGFloat beamMinY = MIN(beamEnd.y, beamStart.y);
            CGFloat beamMaxY = MAX(beamEnd.y, beamStart.y);
            BOOL yRangeIntersection = y>=beamMinY && y<=beamMaxY;
            if (!yRangeIntersection) {
                return CGPointZero;
            }
            double(^x)(double) = ^(double y) {
                //x-x1=(1/m)(y-y1)
                double invSlope = (beamEnd.x-beamStart.x)/(beamEnd.y-beamStart.y);
                double intercept = beamStart.x - invSlope*beamStart.y;
                return invSlope*y + intercept;
            };
            CGFloat intercept = x(y);
            if (intercept>=min && intercept<=max) {
                return CGPointMake(intercept, y);;
            }
        }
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
            for (int n=0; n<2; n++) {
                if (beamPower>=0) {
                    CGPoint beforeMove = endPoint;
                    endPoint.y+=10*sinf(angle);
                    endPoint.x+=10*cosf(angle);
                    double distance = sqrt(pow(endPoint.x-beforeMove.x,2)+pow(endPoint.y-beforeMove.y, 2));
                    double powerReduction = distance*.3;
                    [path addLineToPoint:endPoint];
                    beamPower-=powerReduction;
                    point=endPoint;
                }
                //get away from wall
            }
        }
    
    }
    return path;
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
            path=[UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:0 endAngle:2*M_PI clockwise:YES];
            
            CGRect rect;
            if (lazer.orientation==OrientationBottom||lazer.orientation==OrientationTop) {
                rect.size.height=LAZER_PROTRUSION+radius;
                rect.size.width = LAZER_THICKNESS;
                rect.origin.y=center.y;
                rect.origin.x=center.x-LAZER_THICKNESS/2.0;
                if (lazer.orientation==OrientationTop) rect.origin.y-=rect.size.height;
            } else {
                rect.size.height = LAZER_THICKNESS;
                rect.size.width=LAZER_PROTRUSION+radius;
                rect.origin.x=center.x;
                rect.origin.y=center.y-LAZER_THICKNESS/2.0;
                if (lazer.orientation==OrientationLeft) rect.origin.x-=rect.size.width;
            }
            [path appendPath:[UIBezierPath bezierPathWithRect:rect]];
            
            [path appendPath:[self beamPathForLazer:lazer center:center startAngle:lazer.angle]];
        }
    }
    return path;
}



@end
