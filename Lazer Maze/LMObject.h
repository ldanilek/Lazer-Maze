//
//  LMObject.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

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
    OrientationUniform,//like fog?
    OrientationDiagonalTopToBottom,//left to right
    OrientationDiagonalBottomToTop,//left to right
} LMOrientation;

static BOOL LMOrientationIsHorizontal(LMOrientation orientation) {
    return orientation==OrientationBottom || orientation==OrientationTop;
}

//color can be identified by wavelength, in nanometers
typedef enum {
    ColorRed = 650,
    ColorBlue = 475,
    ColorYellow = 570,
    ColorOrange = 590,
    ColorGreen = 510,
    
    ColorWhite,
    ColorBlack,
    ColorDarkGray,
    ColorLightGray,
    ColorClear,
} LMColor;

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

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation;
- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color;
- (double)reflectingAngle;

@end

#define ANGLE_ROUNDING_PROXIMITY .05

static double roundAngle(double angleInRadians) {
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
    return angleInRadians;
}
