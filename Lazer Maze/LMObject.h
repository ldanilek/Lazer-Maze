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

@protocol LMLinkableObject <NSObject>

- (void)turnOn;
- (void)turnOff;

@end

@protocol LMSelectableObject <NSObject>//can be selected and therefore possibly rotated and changed
@required


@optional

- (double)angle;
- (void)setAngle:(double)angle;
@property (nonatomic) CGPoint centerPoint;//only if moving

@end



@interface LMObject : NSObject

@property LMColor color;
@property LMOrientation orientation;
@property LMLocation location;
@property BOOL shouldDisplay;

- (BOOL)absorbtionDoesSomething;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation;
- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color;//designated initializer
- (double)reflectingAngle;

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
