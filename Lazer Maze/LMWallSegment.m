//
//  LMWallSegment.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMWallSegment.h"

@implementation LMWallSegment

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}
    
#define WALL_THICKNESS .1//3/76.8
    
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    CGFloat x = self.location.horizontalIndex;
    CGFloat y = self.location.verticalIndex;
    
    if (self.orientation==OrientationBottom) {
        *end1= CGPointMake(x, y+1);
        *end2 = CGPointMake(x+1, y+1);
    } else if (self.orientation==OrientationTop) {
        *end1 = CGPointMake(x, y);
        *end2=CGPointMake(x+1, y);
    } else if (self.orientation==OrientationRight) {
        *end1 = CGPointMake(x+1, y);
        *end2 = CGPointMake(x+1, y+1);
    } else if (self.orientation==OrientationLeft) { //left
        *end1 = CGPointMake(x, y);
        *end2 = CGPointMake(x, y+1);
    } else if (self.orientation==OrientationDiagonalTopToBottom) {
        *end1 = CGPointMake(x, y);
        *end2 = CGPointMake(x+1, y+1);
    } else {
        *end1 = CGPointMake(x, y+1);
        *end2 = CGPointMake(x+1, y);
    }
    
    return WALL_THICKNESS;
}

- (void)setColor:(LMColor)color {
    super.color=color;
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation||OrientationDiagonalBottomToTop==orientation||OrientationDiagonalTopToBottom==orientation) {
        super.orientation=orientation;
    }
}

- (double)reflectingAngle {
    if (self.orientation==OrientationDiagonalTopToBottom) {
        return M_PI/4;
    }
    if (self.orientation==OrientationDiagonalBottomToTop) {
        return M_PI*3/4;
    }
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation {
    if (self=[self init]) {
        LMLocation location;
        location.horizontalIndex=x;
        location.verticalIndex=y;
        self.location=location;
        self.orientation=orientation;
        self.color=ColorLightGray;
        self.wallType=LMWall;
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeInt:self.wallType forKey:@"type"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.wallType=[aDecoder decodeIntForKey:@"type"];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    LMWallSegment *wall = [super copyWithZone:zone];
    wall.wallType=self.wallType;
    return wall;
}

- (BOOL)isTranslucent {
    return self.wallType==LMTintedWindow;
}

- (BOOL)isTransparent {
    return self.wallType==LMWindow;
}

- (BOOL)reflectsAndTransmitsLazer:(LMObject *)lazer {
    return self.wallType==LMReflectiveWindow;
}

@end
