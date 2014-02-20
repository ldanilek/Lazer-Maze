//
//  LMPortal.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/8/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMPortal.h"

#define PORTAL_THICKNESS 0.2

@implementation LMPortal

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}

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
    
    return PORTAL_THICKNESS;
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

@end
