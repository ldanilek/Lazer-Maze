//
//  LMButton.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMButton.h"

@implementation LMButton
    
@synthesize activations=_activations;
- (BOOL)isActivated {
    return self.activations>0;
}
- (void)deactivate {
    self.activations--;
    if (!self.isActivated) {
        [self changeActivated:NO];
    }
}
- (void)activate {
    self.activations++;
    if (self.activations==1) {
        [self changeActivated:YES];
    }
}
    
#define BUTTON_LENGTH 50/76.8
#define BUTTON_THICKNESS 10./76.8
#define BUTTON_HIGHLIGHT 3/32.
    
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    CGFloat x = self.location.horizontalIndex;
    CGFloat y = self.location.verticalIndex;
    CGFloat buttonLength = BUTTON_LENGTH;
    CGFloat thickness = BUTTON_THICKNESS;
    if (self.orientation==OrientationBottom) {
        *end1= CGPointMake(x+.5-buttonLength/2, y+1-thickness/2);
        *end2 = CGPointMake(x+.5+buttonLength/2, y+1-thickness/2);
    } else if (self.orientation==OrientationTop) {
        *end1=CGPointMake(x+.5-buttonLength/2, y+thickness/2);
        *end2=CGPointMake(x+.5+buttonLength/2, y+thickness/2);
    } else if (self.orientation==OrientationRight) {
        *end1 = CGPointMake(x+1-thickness/2, y+.5-buttonLength/2);
        *end2 = CGPointMake(x+1-thickness/2, y+.5+buttonLength/2);
    } else { //left
        *end1 = CGPointMake(x+thickness/2, y+.5-buttonLength/2);
        *end2 = CGPointMake(x+thickness/2, y+.5+buttonLength/2);
    }
    return thickness;
}

- (CGFloat)highlightedThicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    CGFloat x = self.location.horizontalIndex;
    CGFloat y = self.location.verticalIndex;
    CGFloat buttonLength = BUTTON_LENGTH+BUTTON_HIGHLIGHT*2;
    CGFloat thickness = BUTTON_THICKNESS+BUTTON_HIGHLIGHT;
    if (self.orientation==OrientationBottom) {
        *end1= CGPointMake(x+.5-buttonLength/2, y+1-thickness/2);
        *end2 = CGPointMake(x+.5+buttonLength/2, y+1-thickness/2);
    } else if (self.orientation==OrientationTop) {
        *end1=CGPointMake(x+.5-buttonLength/2, y+thickness/2);
        *end2=CGPointMake(x+.5+buttonLength/2, y+thickness/2);
    } else if (self.orientation==OrientationRight) {
        *end1 = CGPointMake(x+1-thickness/2, y+.5-buttonLength/2);
        *end2 = CGPointMake(x+1-thickness/2, y+.5+buttonLength/2);
    } else { //left
        *end1 = CGPointMake(x+thickness/2, y+.5-buttonLength/2);
        *end2 = CGPointMake(x+thickness/2, y+.5+buttonLength/2);
    }
    return thickness;
}

- (BOOL)absorbtionDoesSomething {
    return YES;
}

- (double)reflectingAngle {
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

- (void)changeActivated:(BOOL)activated {
    if (activated) {
        for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
            [object addActivation:self.activations];
            //[object turnOn];
        }
    } else {
        for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
            [object removeActivation:self.activations];
        }
    }
}

- (void)touchWithBeamOfColor:(LMColor)color {
    
}

- (id)copyWithZone:(NSZone *)zone {
    return [NSKeyedUnarchiver unarchiveObjectWithData:[NSKeyedArchiver archivedDataWithRootObject:self]];
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeDouble:self.activations forKey:@"activations"];
    [aCoder encodeObject:self.linkedObjects forKey:@"linked"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.activations=[aDecoder decodeDoubleForKey:@"activations"];
        self.linkedObjects=[aDecoder decodeObjectForKey:@"linked"];
    }
    return self;
}

@end
