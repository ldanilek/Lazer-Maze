//
//  LMMirror.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMMirror.h"

@implementation LMMirror
    
- (void)overload {
    [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_MIRROR_OVERLOADED object:self];
}
    
#define MIRROR_LENGTH 53/76.8
#define MIRROR_THICKNESS 3/76.8
    
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    double xDifference = MIRROR_LENGTH/2*cos(self.angle);
    double yDifference = MIRROR_LENGTH/2*sin(self.angle);
    *end1 = CGPointMake(self.centerPoint.x+xDifference, self.centerPoint.y+yDifference);
    *end2 = CGPointMake(self.centerPoint.x-xDifference, self.centerPoint.y-yDifference);
    
    return MIRROR_THICKNESS;
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationDiagonalBottomToTop||orientation==OrientationDiagonalTopToBottom) {
        super.orientation=orientation;
    }
    if (self.orientation==OrientationDiagonalBottomToTop) {
        self.angle = 3*M_PI/4;
    }
    if (self.orientation==OrientationDiagonalTopToBottom) {
        self.angle = M_PI/4;
    }
}

- (double)reflectingAngle {
    return self.angle;
}

- (void)setAngle:(double)angle {
    while (angle>M_PI) {
        angle-=M_PI;
    }
    while (angle<0) {
        angle+=M_PI;
    }
    _angle=roundAngle(angle);
}
    
- (void)setLocation:(LMLocation)location {
    super.location=location;
    self.centerPoint=CGPointMake(location.horizontalIndex+.5, location.verticalIndex+.5);
}

- (id)copyWithZone:(NSZone *)zone {
    LMMirror *mirror = [super copyWithZone:zone];
    mirror.centerPoint=self.centerPoint;
    mirror.angle = self.angle;
    return mirror;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeObject:[LMPoint point:self.centerPoint] forKey:@"centerPoint"];
    [aCoder encodeDouble:self.angle forKey:@"angle"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.angle=[aDecoder decodeDoubleForKey:@"angle"];
        self.centerPoint=[(LMPoint *)[aDecoder decodeObjectForKey:@"centerPoint"] point];
    }
    return self;
}

@end
