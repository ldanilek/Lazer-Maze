//
//  LMDoor.m
//  Lazer Maze
//
//  Created by Lee Danilek on 6/26/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMDoor.h"

@interface LMDoor ()

@property BOOL opening;
@property (nonatomic) int activations;
- (void)setOpen:(BOOL)open;

@end

@implementation LMDoor

#define ANIMATING 50 //frames in total

- (void)changeAngle:(NSArray *)info {
    double timeInterval = [info[3] doubleValue];
    double timeTotal = [info[2] doubleValue];
    double startAngle = [info[0] doubleValue];
    double endAngle = [info[1] doubleValue];
    double totalChangeNeeded = endAngle-startAngle;
    double dCOverdT = totalChangeNeeded/timeTotal;
    double angleChange = dCOverdT*timeInterval;
    
    [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_UPDATE_CHANGING object:self];
    LMOrientation destOrientation = [info[4] intValue];
    if ((self.opening&&destOrientation==self.closedOrientation) || (!self.opening && destOrientation==self.openOrientation)) {
        return;
    } else {
        self.angle+=angleChange;
    }
    if ((startAngle<self.angle&&self.angle<endAngle) || (endAngle<self.angle&&self.angle<startAngle)) {
        [self performSelector:@selector(changeAngle:) withObject:info afterDelay:timeInterval];
    } else {
        self.orientation=destOrientation;
    }
}

- (void)changeAngle:(double)angle1 toAngle:(double)angle2 duration:(double)time finalOrientation:(LMOrientation)orientation {
    [self changeAngle:@[@(angle1),@(angle2),@(time),@(time/ANIMATING),@(orientation)]];
}


- (void)open {
    self.activations++;
}

#define DURATION .8

- (void)setOpen:(BOOL)open {
    _open=open;
    BOOL opening = self.opening;
    if (open) {
        self.opening=YES;
        [self animateOrientationChange:self.openOrientation withDuration:DURATION wasOpening:opening];
    } else {
        self.opening=NO;
        [self animateOrientationChange:self.closedOrientation withDuration:DURATION wasOpening:opening];
    }
}

- (double)angleInOrientation:(LMOrientation)orientation {
    LMOrientation startOrientation = self.orientation;
    double startAngle = self.angle;
    self.orientation=orientation;
    double angleResult = self.angle;
    self.orientation=startOrientation;
    self.angle=startAngle;
    return angleResult;
}

- (void)animateOrientationChange:(LMOrientation)newOrientation withDuration:(double)time wasOpening:(BOOL)opening {
    double startAngle = self.angle;
    if (startAngle!=[self angleInOrientation:self.orientation]) {
        LMOrientation currentOrientation = self.openOrientation;
        if (!opening) {
            currentOrientation = self.closedOrientation;
        }
        startAngle = [self angleInOrientation:currentOrientation];
    }
    
    [self changeAngle:startAngle toAngle:[self angleInOrientation:newOrientation] duration:time finalOrientation:newOrientation];
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow||color==ColorOrange||color==ColorGreen) {
        super.color=color;
    }
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation) {
        super.orientation=orientation;
        self.angle=angleFromCornerToCorner(self.hinge, self.swingingCorner);
    }
}

- (void)setOpenOrientation:(LMOrientation)openOrientation {
    _openOrientation=openOrientation;
    self.angle = angleFromCornerToCorner(self.hinge, self.swingingCorner);
}

- (void)setClosedOrientation:(LMOrientation)closedOrientation {
    _closedOrientation = closedOrientation;
    self.angle = angleFromCornerToCorner(self.hinge, self.swingingCorner);
}

- (void)setActivations:(int)activations {
    _activations=activations;
    if (activations==0) {
        [self setOpen:NO];
    } else {
        [self setOpen:YES];
    }
}

- (void)close {
    self.activations--;
}

- (void)setAngle:(double)angle {
    _angle=angle;
}

- (BOOL)hingesBetweenOrientations:(LMOrientation)one :(LMOrientation)two {
    return (self.closedOrientation==one && self.openOrientation==two) || (self.closedOrientation==two && self.openOrientation==one);
}

- (LMOrientation)swingingCorner {
    switch (self.hinge) {
        case OrientationBottomLeft:{
            if (self.orientation==OrientationBottom)return OrientationBottomRight;
            if (self.orientation==OrientationLeft)return OrientationTopLeft;
            break;
        }
            
        case OrientationBottomRight:{
            if (self.orientation==OrientationBottom)return OrientationBottomLeft;
            if (self.orientation==OrientationRight)return OrientationTopRight;
            break;
        }
        
        case OrientationTopRight:{
            if (self.orientation==OrientationTop)return OrientationTopLeft;
            if (self.orientation==OrientationRight)return OrientationBottomRight;
            break;
        }
        
        case OrientationTopLeft:{
            if (self.orientation==OrientationTop)return OrientationTopRight;
            if (self.orientation==OrientationLeft)return OrientationBottomLeft;
            break;
        }
            
        default:
            break;
    }
    return OrientationCenter;
}

- (LMOrientation)hinge {
    if ([self hingesBetweenOrientations:OrientationTop :OrientationRight]) {
        return OrientationTopRight;
    }
    if ([self hingesBetweenOrientations:OrientationTop :OrientationLeft]) {
        return OrientationTopLeft;
    }
    if ([self hingesBetweenOrientations:OrientationBottom :OrientationLeft]) {
        return OrientationBottomLeft;
    }
    if ([self hingesBetweenOrientations:OrientationBottom :OrientationRight]) {
        return OrientationBottomRight;
    }
    return OrientationCenter;
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation openOrientation:(LMOrientation)open withColor:(LMColor)color {
    if (self=[super initWithLocationX:x y:y atOrientation:orientation withColor:color]) {
        self.closedOrientation=orientation;
        self.openOrientation=open;
    }
    return self;
}

- (void)turnOn {
    [self open];
}

- (void)turnOff {
    [self close];
}

- (double)reflectingAngle {
    return M_PI-self.angle;
}

@end
