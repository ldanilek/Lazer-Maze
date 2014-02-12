//
//  LMObject.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LMOptions.h"

#define NOTIFICATION_UPDATE_CHANGING @"note: changing object has changed"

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

#define BEAM_LENGTH 100 //really big number. Screen is 10 by 12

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

@interface LMPoint : NSObject <NSCopying, NSCoding>
    
    @property (nonatomic) CGPoint point;
+ (LMPoint *)point:(CGPoint)point;
    
    @end

@interface NSString (Contains)

- (BOOL)containsSubstring:(NSString *)sub;

@end

@implementation NSString (Contains)

- (BOOL)containsSubstring:(NSString *)sub {
    return [self rangeOfString:sub].length==sub.length;
}

@end

typedef struct {
    unsigned int horizontalIndex;//zero is left
    unsigned int verticalIndex;//zero is top
} LMLocation;

typedef enum {
    OrientationUp,
    OrientationTop=OrientationUp,
    OrientationLeft,
    OrientationRight,
    OrientationDown,
    OrientationBottom=OrientationDown,
    OrientationCenter,
    OrientationDiagonalTopToBottom,//left to right
    OrientationDiagonalBottomToTop,//left to right
    //corners
    OrientationTopRight,
    OrientationTopLeft,
    OrientationBottomRight,
    OrientationBottomLeft,
} LMOrientation;

//corners are adjacent
static double angleFromCornerToCorner(LMOrientation start, LMOrientation end) {
    if (start==OrientationTopLeft) {
        if (end==OrientationTopRight) {
            return 0;
        } else {//bottom left
            return -M_PI_2;
        }
    } else if (start==OrientationTopRight) {
        if (end==OrientationTopLeft) {
            return M_PI;
        } else {//bottom right
            return -M_PI_2;
        }
    } else if (start==OrientationBottomLeft) {
        if (end==OrientationTopLeft) {
            return M_PI_2;
        } else {//bottom right
            return 0;
        }
    } else {//bottom right
        if (end==OrientationBottomLeft) {
            return M_PI;
        } else {//top right
            return M_PI_2;
        }
    }
}

static BOOL LMOrientationIsHorizontal(LMOrientation orientation) {
    return orientation==OrientationBottom || orientation==OrientationTop;
}

static LMOrientation LMOrientationMakeFromString(NSString *orientationString) {
    NSString *lower = [orientationString lowercaseString];
    if ([lower containsSubstring:@"diagonal"]||[lower containsSubstring:@"-"]||([lower containsSubstring:@"top"]&&[lower containsSubstring:@"bottom"])) {//diagonal
        if ([lower rangeOfString:@"top"].location<[lower rangeOfString:@"bottom"].location) {
            return OrientationDiagonalTopToBottom;
        } else {
            return OrientationDiagonalBottomToTop;
        }
    } else {//not diagonal
        if ([lower containsSubstring:@"topleft"]) {
            return OrientationTopLeft;
        } else if ([lower containsSubstring:@"topright"]) {
            return OrientationTopRight;
        } else if ([lower containsSubstring:@"bottomleft"]) {
            return OrientationBottomLeft;
        } else if ([lower containsSubstring:@"bottomright"]) {
            return OrientationBottomRight;
        }
        if ([lower containsSubstring:@"up"]||[lower containsSubstring:@"top"]) {
            return OrientationUp;
        } else if ([lower containsSubstring:@"down"]||[lower containsSubstring:@"bottom"]) {
            return OrientationDown;
        } else if ([lower containsSubstring:@"left"]) {
            return OrientationLeft;
        } else if ([lower containsSubstring:@"right"]) {
            return OrientationRight;
        }
    }
    return OrientationCenter;
}

//color can be identified by wavelength, in nanometers
typedef enum {
    ColorRed = 650,
    ColorBlue = 480,
    ColorYellow = 570,
    ColorOrange = 590,
    ColorGreen = 510,
    
    ColorWhite,
    ColorBlack,
    ColorDarkGray,
    ColorLightGray,
    ColorClear,
} LMColor;

static LMColor LMColorMakeFromString(NSString *colorString) {
    NSString *lower = [colorString lowercaseString];
    if ([lower containsSubstring:@"red"]) {
        return ColorRed;
    } else if ([lower containsSubstring:@"blue"]) {
        return ColorBlue;
    } else if ([lower containsSubstring:@"yellow"]) {
        return ColorYellow;
    } else if ([lower containsSubstring:@"orange"]) {
        return ColorOrange;
    } else if ([lower containsSubstring:@"green"]) {
        return ColorGreen;
    } else if ([lower containsSubstring:@"white"]) {
        return ColorWhite;
    } else if ([lower containsSubstring:@"black"]) {
        return ColorBlack;
    } else if ([lower containsSubstring:@"dark"]) {
        return ColorDarkGray;
    } else if ([lower containsSubstring:@"light"]) {
        return ColorLightGray;
    } else {
        return ColorClear;
    }
}

//like lazer and door
@protocol LMLinkableObject <NSObject, NSCoding, NSCopying>

- (void)removeActivation:(double)activation;
- (void)addActivation:(double)activation;

//private
@property (atomic) double activations;

@end

//lazer and mirror
@protocol LMSelectableObject <NSObject, NSCopying, NSCoding>//can be selected and therefore possibly rotated and changed
@required


@optional

- (double)angle;
- (void)setAngle:(double)angle;
@property (nonatomic) CGPoint centerPoint;//only if moving

@end

//like button and goal
@protocol LMActivatibleObject <NSObject, NSCopying, NSCoding>

- (void)addActivation:(double)activation;
- (void)removeActivation:(double)activation;
@property (nonatomic, readonly, getter = isActivated) BOOL activated;

//private
@property (atomic) double activations;

@end



@interface LMObject : NSObject <NSCopying, NSCoding>

@property LMColor color;
@property LMOrientation orientation;
@property LMLocation location;
@property BOOL shouldDisplay;

- (BOOL)absorbtionDoesSomething;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation;
- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color;//designated initializer
//also allowed to call [super initWithCoder:]
- (double)reflectingAngle;
- (double)reflectingAngleAtPoint:(CGPoint)point;

//since no actual screen size is known, everything is proportional to unitHeight=unitWidth=1
//must be overwritten if not rectangular
- (CGPoint)pointWhereBeamHits:(LMGBeamRay)beam;
//only for rectangular objects. must be overwritten
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2;
//only for highlightable rectangular objects. must be overwritten
- (CGFloat)highlightedThicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2;

//does not throw exception. can return 0
- (NSArray *)drawnCorners;
- (NSArray *)highlightCorners;
- (CGFloat)drawnRadius;
- (CGFloat)highlightRadius;
- (LMPoint *)drawnCenter;

@end

#define ANGLE_ROUNDING_PROXIMITY .05

static double roundAngle(double angleInRadians) {
    if ([LMOptions snapAngle]) {
        BOOL(^reallyClose)(double) = ^(double number) {
            double difference = ABS(number-angleInRadians);
            return (BOOL)(difference<ANGLE_ROUNDING_PROXIMITY);
        };
        if (reallyClose(0)) {
            return 0;
        }
        if (reallyClose(M_PI/2)) {
            return M_PI/2;
        }
        if (reallyClose(M_PI)) {
            return M_PI;
        }
        if (reallyClose(3*M_PI/2)) {
            return 3*M_PI/2;
        }
        if (reallyClose(M_PI/4)) {
            return M_PI/4;
        }
        if (reallyClose(3*M_PI/4)) {
            return 3*M_PI/4;
        }
        if (reallyClose(5*M_PI/4)) {
            return 5*M_PI/4;
        }
        if (reallyClose(7*M_PI/4)) {
            return 7*M_PI/4;
        }
        if (reallyClose(2*M_PI)) {
            return 2*M_PI;
        }
    }
    
    return angleInRadians;
}

#pragma mark - INTERSECTIONS

#define VERTICAL_CUTOFF .01
static CGPoint intersectionOfVerticalSegmentAndOther(CGPoint a, CGPoint b, CGPoint c, CGPoint d) {
    //check if other is vertical
    if (ABS(c.x-d.x)<VERTICAL_CUTOFF) {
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
    if (ABS(a.x-b.x)<VERTICAL_CUTOFF) {//segment1 is vertical
        if (ABS(c.x-d.x)<VERTICAL_CUTOFF) return CGPointZero;//both vertical, parallel
        return intersectionOfVerticalSegmentAndOther(a, b, c, d);
    }
    if (ABS(c.x-d.x)<VERTICAL_CUTOFF) {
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
