//
//  LMDoor.m
//  Lazer Maze
//
//  Created by Lee Danilek on 6/26/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMDoor.h"
#import "LMLazer.h"

@interface LMDoor ()

@property (weak) LMLazer *negativeFeedbackLazer;

@end

#define DOOR_THICKNESS 7/76.8

@implementation LMDoor

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}

#define TIME_CHANGE_FOR_CALCULATION .01
- (BOOL)reflectsAndTransmitsLazer:(LMLazer *)lazer {
    //can only reflect and transmit (superposition) if it is being activated by the lazer
    //this is getting called when the door is not activated.
    if (!self.delegate.calculating && (!self.negativeFeedbackLazer||self.negativeFeedbackLazer==lazer)) {//avoid infinite recursion
        
        self.delegate.calculating=self;
        //store angle to reset at the end
        double storedAngle = self.angle;
        double beginningActivations = self.activations;
        //find angles resulting from future motions
        [self move:TIME_CHANGE_FOR_CALCULATION];
        [self.delegate updateDueToChanges];
        NSSet *activatingLazersAfterMove = [self.delegate lazersPoweringObject:self];
        if (![activatingLazersAfterMove containsObject:lazer]) {
            self.angle=storedAngle;
            [self.delegate updateDueToChanges];
            self.delegate.calculating=nil;
            return NO;
        }
        double activationsAfterMove = self.activations;
        [self move:TIME_CHANGE_FOR_CALCULATION];
        [self.delegate updateDueToChanges];
        double activationsAfterMoveBack = self.activations;
        
        BOOL superposition = beginningActivations==activationsAfterMoveBack && beginningActivations!=activationsAfterMove;
        if (superposition) {
            NSSet *nowPowering = [self.delegate lazersPoweringObject:self];
            superposition = ![nowPowering containsObject:lazer];//the lazer parameter must be activating the door in one frame but not the other
        }
        self.angle=storedAngle;
        [self.delegate updateDueToChanges];
        self.delegate.calculating=nil;
        
        if (superposition) {
            self.negativeFeedbackLazer=lazer;
        } else {
            self.negativeFeedbackLazer=nil;
        }
        
        return superposition;
    } else if (self.delegate.calculating==self) {
        return NO;
    } else if (self.delegate.calculating) {//calculating, but not me. don't recalculate, just go with what I know
        return [self.negativeFeedbackLazer isEqual:lazer];
    } else {
        return NO;//huh? what goes here?
    }
}

@synthesize activations=_activations;

- (void)addActivation:(double)activation {
    self.activations+=activation;
}

- (void)setActivations:(double)activations {
    if (activations>=0) {
        if (!self.delegate.calculating) {
            NSLog(@"setActivations:%g", activations);
        }
        
        _activations=activations;
    }
}

- (void)removeActivation:(double)activation {
    self.activations-=activation;
}
    
- (CGPoint)hingePoint {
    //center
    CGFloat x=self.location.horizontalIndex+.5;
    CGFloat y=self.location.verticalIndex+.5;
    CGFloat xDistToCorners = .5;
    CGFloat yDistToCorners = .5;
    if (self.hinge==OrientationTopLeft) {
        x-=xDistToCorners;
        y-=yDistToCorners;
    } else if (self.hinge==OrientationTopRight) {
        x+=xDistToCorners;
        y-=yDistToCorners;
    } else if (self.hinge==OrientationBottomLeft) {
        x-=xDistToCorners;
        y+=yDistToCorners;
    } else if (self.hinge==OrientationBottomRight) {
        x+=xDistToCorners;
        y+=yDistToCorners;
    }
    return CGPointMake(x, y);
}
    
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    double xDifference = cos(self.angle);
    double yDifference = sin(self.angle);
    CGPoint hingePoint = [self hingePoint];
    *end1=hingePoint;
    *end2 = CGPointMake(hingePoint.x+xDifference, hingePoint.y-yDifference);
    
    return DOOR_THICKNESS;
}

#define DTHETA_DT 10

//all this does is change the angle. to reset, just reset the angle
//speed of door depends on activations
- (BOOL)move:(double)timestep {
    double power = self.activationPower;
    //when power=0, multiplier = -1;
    //when power=1, multiplier = 1;
    //linear relationship
    //slope = 2;
    //multiplier = power*slope - 1
    double multiplier = power*2 - 1;

    double oldAngle = self.angle;
    double angleChange = DTHETA_DT*timestep*self.angleDirection*multiplier;
    
    self.angle+=angleChange;
    if (self.angle>self.maxAngle) self.angle=self.maxAngle;
    if (self.angle<self.minAngle) self.angle=self.minAngle;
    if (!self.delegate.calculating && oldAngle!=self.angle) {
        NSLog(@"uh oh");
    }
    return oldAngle!=self.angle;
}

- (double)activationPower {
    return MIN(MAX(self.activations, 0), 1);
}

- (void)open {
    self.activations++;
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow||color==ColorOrange||color==ColorGreen) {
        super.color=color;
    }
}

- (void)close {
    self.activations--;
}

- (void)setAngle:(double)angle {
    _angle=angle;
}

@synthesize hinge=_hinge;

//sets hinge, angle, minAngle, and maxAngle
- (void)setClosedOrientation:(LMOrientation)closed openOrientation:(LMOrientation)open {
    BOOL(^hinges)(LMOrientation, LMOrientation) = ^BOOL(LMOrientation one, LMOrientation two) {
        return (one==closed&&two==open)||(two==closed&&one==open);
    };
    if (hinges(OrientationTop, OrientationRight)) {
        _hinge = OrientationTopRight;
    } else if (hinges(OrientationTop, OrientationLeft)) {
        _hinge = OrientationTopLeft;
    } else if (hinges(OrientationBottom, OrientationLeft)) {
        _hinge = OrientationBottomLeft;
    } else if (hinges(OrientationBottom, OrientationRight)) {
        _hinge = OrientationBottomRight;
    } else {
        _hinge = OrientationCenter;
    }
    
    //find swinging corner
    LMOrientation swingingCorner = OrientationCenter;
    switch (self.hinge) {
        case OrientationBottomLeft:{
            if (closed==OrientationBottom)swingingCorner= OrientationBottomRight;
            if (closed==OrientationLeft)swingingCorner= OrientationTopLeft;
            break;
        }
        
        case OrientationBottomRight:{
            if (closed==OrientationBottom)swingingCorner= OrientationBottomLeft;
            if (closed==OrientationRight)swingingCorner= OrientationTopRight;
            break;
        }
        
        case OrientationTopRight:{
            if (closed==OrientationTop)swingingCorner= OrientationTopLeft;
            if (closed==OrientationRight)swingingCorner= OrientationBottomRight;
            break;
        }
        
        case OrientationTopLeft:{
            if (closed==OrientationTop)swingingCorner= OrientationTopRight;
            if (closed==OrientationLeft)swingingCorner= OrientationBottomLeft;
            break;
        }
        default:
        break;
    }
    
    //find place corner will be swinging to
    LMOrientation futureSwingingCorner = OrientationCenter;
    switch (self.hinge) {
        case OrientationBottomLeft:{
            if (open==OrientationBottom)futureSwingingCorner= OrientationBottomRight;
            if (open==OrientationLeft)futureSwingingCorner= OrientationTopLeft;
            break;
        }
        
        case OrientationBottomRight:{
            if (open==OrientationBottom)futureSwingingCorner= OrientationBottomLeft;
            if (open==OrientationRight)futureSwingingCorner= OrientationTopRight;
            break;
        }
        
        case OrientationTopRight:{
            if (open==OrientationTop)futureSwingingCorner= OrientationTopLeft;
            if (open==OrientationRight)futureSwingingCorner= OrientationBottomRight;
            break;
        }
        
        case OrientationTopLeft:{
            if (open==OrientationTop)futureSwingingCorner= OrientationTopRight;
            if (open==OrientationLeft)futureSwingingCorner= OrientationBottomLeft;
            break;
        }
        default:
        break;
    }
    
    //now set angle
    double angle1 =angleFromCornerToCorner(_hinge, swingingCorner);
    
    //now set max and min angles
    double angle2 = angleFromCornerToCorner(self.hinge, futureSwingingCorner);
    if (fabs(angle1-angle2)>M_PI_2+.01) {
        angle1+=M_PI*2;
        if (fabs(angle1-angle2)>M_PI_2+.01) {
            angle1-=4*M_PI;
        }
    }
    self.angle=angle1;
    
    if (angle1>angle2) {
        _maxAngle=angle1;
        _minAngle=angle2;
        _angleDirection=-1;
    } else {
        _minAngle=angle1;
        _maxAngle=angle2;
        _angleDirection=1;
    }
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation openOrientation:(LMOrientation)open withColor:(LMColor)color {
    if (self=[super initWithLocationX:x y:y atOrientation:orientation withColor:color]) {
        [self setClosedOrientation:orientation openOrientation:open];
    }
    return self;
}

- (void)turnOn {
    [self open];
}

- (void)turnOff {
    [self close];
}

- (BOOL)activated {
    return self.activations>0;
}

- (NSUInteger)hash {
    return [super hash]^[[NSNumber numberWithDouble:self.angle] hash];
}

- (BOOL)isEqual:(LMDoor *)object {
    return [super isEqual:object] && ABS(self.minAngle-[object minAngle])<.01 && ABS(self.maxAngle-[object maxAngle])<.01;
}

- (double)reflectingAngle {
    return M_PI-self.angle;
}

- (id)copyWithZone:(NSZone *)zone {
    LMDoor *door = [super copyWithZone:zone];
    door.angle = self.angle;
    door.activations=self.activations;
    return door;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeDouble:self.angle forKey:@"angle"];
    [aCoder encodeDouble:self.activations forKey:@"activations"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.angle=[aDecoder decodeDoubleForKey:@"angle"];
        self.activations=[aDecoder decodeDoubleForKey:@"activations"];
    }
    return self;
}

- (NSString *)description {
    return [super.description stringByAppendingFormat:@" withActivations:%g", self.activations];
}

@end
