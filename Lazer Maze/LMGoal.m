//
//  LMGoal.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMGoal.h"

#define GOAL_RADIUS 8./32
#define GOAL_HIGHLIGHT 4./32

@implementation LMGoal

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}

@synthesize activations=_activations;
- (BOOL)isActivated {
    return self.activations>0;
}
- (void)removeActivation:(double)activation {
    self.activations-=activation;
}
- (void)addActivation:(double)activation {
    self.activations+=activation;
    if ([self isActivated]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:GOAL_ACTIVATED_NOTIFICATION object:self];
    }
}
    
- (CGFloat)drawnRadius {
    return GOAL_RADIUS;
}
    
- (double)reflectingAngleAtPoint:(CGPoint)point {
    //circle, find angle of tangent at point
    CGPoint center = CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    double slopeOfRadius = (center.y-point.y)/(center.x-point.x);
    double perpendicularSlope = -1/slopeOfRadius;
    double angle = atan(perpendicularSlope);
    return angle;
}
    
- (CGPoint)pointWhereBeamHits:(LMGBeamRay)beam {
    CGPoint beamStart = beam.start;
    CGPoint beamEnd = endOfBeam(beam);
    CGPoint center = CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    return intersectionOfSegmentAndCircle(beamStart, beamEnd, center, GOAL_RADIUS);
}

- (BOOL)absorbtionDoesSomething {
    return YES;
}
    
- (CGFloat)highlightRadius {
    return GOAL_RADIUS+GOAL_HIGHLIGHT;
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorGreen||color==ColorOrange||color==ColorYellow||color==ColorBlue) {
        super.color=color;
    }
}

- (id)copyWithZone:(NSZone *)zone {
    LMGoal *goal = [super copyWithZone:zone];
    goal.activations=self.activations;
    return goal;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeDouble:self.activations forKey:@"activations"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.activations=[aDecoder decodeDoubleForKey:@"activations"];
    }
    return self;
}

@end
