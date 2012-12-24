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

typedef enum {
    ColorRed,
    ColorBlue,
    ColorYellow,
    ColorWhite,
    ColorBlack,
    ColorGray,
    ColorClear,
} LMColor;

@interface LMObject : NSObject

@property (nonatomic) LMColor color;
@property (nonatomic) LMOrientation orientation;
@property (nonatomic) LMLocation location;
@property (nonatomic) BOOL shouldDisplay;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation;
- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color;
- (double)reflectingAngle;

@end
