//
//  LMLazer.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMLazer.h"
#import "LMLevel.h"
#import "LMMirror.h"

#define LAZER_PROTRUSION .1//4./32
#define LAZER_THICKNESS .4//6./32
#define LAZER_RADIUS LAZER_THICKNESS/2//.2

#define UNCHECKED_BOUNCE_DISTANCE 0.5/32 //this is the maximum distance between points of intersection

@interface LMLazer ()

@end

@implementation LMLazer

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}

@synthesize activations=_activations;
- (void)setActivations:(double)activations {
    if (activations>=0) {
        _activations=activations;
    }
}

- (BOOL)beamOverlapsWith:(LMLazer *)otherLazer {
    NSSet *beams = self.beamSegments;
    NSSet *otherBeams = otherLazer.beamSegments;
    for (LMBeamSegment *beam in beams) {
        CGPoint a = beam.startPoint;
        CGPoint b = beam.endPoint;
        for (LMBeamSegment *otherBeam in otherBeams) {
            CGPoint c = otherBeam.startPoint;
            CGPoint d = otherBeam.endPoint;
            CGPoint intersection = intersectionOfSegments(a, b, c, d);
            if (intersection.x || intersection.y) {
                return YES;
            }
        }
    }
    return NO;
}

- (CGFloat)drawnRadius {
    return LAZER_RADIUS;
}

- (double)reflectingAngleAtPoint:(CGPoint)point {
    CGFloat radius = LAZER_RADIUS;
    CGPoint center = CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    if (ABS(CGPointDistance(center, point) - radius) < .01) {
        //on circular part
        double slopeOfRadius = (center.y-point.y)/(center.x-point.x);
        double perpendicularSlope = -1/slopeOfRadius;
        double angle = atan(perpendicularSlope);
        return angle;
    } else {
        CGPoint start;
        CGPoint end;
        CGFloat thickness =  [self thicknessWithEndpoints:&start :&end];
        //if the point is within thickness/2 of start or end, object has been hit on the edge
        double maxDistanceToEdge = thickness/2;
        if (CGPointDistance(point, start)<maxDistanceToEdge || CGPointDistance(point, end)<maxDistanceToEdge) {
            return [self angle]-M_PI/2;
        } else {
            return [self angle];
        }
    }
}

#define YELLOW_POWER 8
#define BLUE_POWER 11
#define GREEN_POWER 9
#define ORANGE_POWER 7
#define RED_POWER 5
#define WHITE_POWER 8

//Lazer Should create an a set of @[point1, point2, objectTouched, superposition]'s given only allObjects and gameType
//represent superposition as thickness, faintness, or dashed line
//find by moving from lazer start to the first intersection with the first object. There, determine what to do.
//If the object has a bouncy color (white or same as lazer), then calculate all beams originating from a reflected position. If beam should also transmit (for example, on a negative-feedback door), then also calculate all beams originating from a transmitted position, exculding for the first beam any further intersections whith the negative-feedback door.
//Actually, all beams should not intersect with the thing they reflect off of / transmit through for one segment after the reflection / transmission.
//if the object has an absorbant color, decide what to do. If object is opaque, stop calculation. If object is transparent (LMWindow), then transmit with no loss in superposition. If object is translucent (LMTintedWindow), then transmit with 50% loss in superposition.
//this whole thing should be in a recursive function somewhere, adding to an NSMutableSet of @[point1, point2, superposition]'s. Don't do any combination-calculation or pre-division into absorbant, reflective, etc. Instead, figure out what to do at the time when an intersection is reached.
//call the recursive function with a given superposition value. From there, divide it by 2 or let it remain the same, depending on the type of object it hits.
//what to do if lazer hits intersection of different-type objects, or even same-type objects?
//if any object in intersection is 100% absorbant, then stop beam.
//if objects in intersection are transparent, ignore them when bouncing/calculating bounce angle.

//start at a certain point, heading in a certain direction, with a certain power and superposition. find all superposition beams that branch off from this beam.
//given reflective objects, which just reflect, absorbant objects, which just absorb and unknown objects, which might do something else or a combination

- (void)setBeamSegments:(NSSet *)beamSegments {
    _beamSegments=beamSegments;
}

#define LENGTH_IN_VACUUM 60

//calculates a set of LMBeamSegments and stores it in beamSegments
//uses the calculated objectsTouched to reset the activations of all objects touched
- (void)recalculateBeamSegmentsWithObjects:(NSOrderedSet *)allObjects gameType:(int)gameType {
    double startPower = self.activationPower;//when reset buttons, don't want to decrease self's power
    //reset all activated things
    int initialActivatedThingsCount = 0;
    //NSString *initialBeams = [self.beamSegments description];
    /*if (!self.delegate.calculating && self.color==590) {
        NSLog(@"wait");
    }*/
    for (LMBeamSegment *initialBeamSegment in self.beamSegments) {
        NSSet *activated = [initialBeamSegment activatedObjects];
        initialActivatedThingsCount+=activated.count;
        /*if (self.color==590) {
            NSLog(@"initial activated:%@", activated);
        }*/
        for (LMObject <LMActivatibleObject> *object in activated) {
            [object removeActivation:initialBeamSegment.superposition/activated.count];
        }
    }
    
    CGFloat beamPower = 0;
    if (gameType==LMLevelFoggy) {
        switch (self.color) {
            case ColorBlue:
            beamPower=BLUE_POWER;
            break;
            
            case ColorGreen:
            beamPower=GREEN_POWER;
            break;
            
            case ColorYellow:
            beamPower=YELLOW_POWER;
            break;
            
            case ColorOrange:
            beamPower=ORANGE_POWER;
            break;
            
            case ColorRed:
            beamPower=RED_POWER;
            break;
            
            case ColorWhite:
            beamPower=WHITE_POWER;
            break;
            
            default:
            NSLog(@"No Such Lazer Color");
            abort();
        }
    } else if (gameType==LMLevelClear) {
        beamPower = LENGTH_IN_VACUUM;
    } else {
        abort();
    }
    
    //create an LMBeamSegment
    LMBeamSegment *beamSegment = [[LMBeamSegment alloc] init];
    beamSegment.lazer=self;
    beamSegment.maxLength=beamPower;
    beamSegment.startAngle=self.angle;
    beamSegment.startPoint=CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    beamSegment.color=self.color;
    beamSegment.startObjects=[NSSet setWithObject:self];
    beamSegment.superposition=startPower;
    
    if (self.color==ColorWhite) {
        beamSegment.color=ColorGreen;
        beamSegment.superposition=startPower/3;
    }
    self.beamSegments = [beamSegment go:allObjects];
    
    if (self.color==ColorWhite) {
#define WHITE_SPREAD .1
        LMBeamSegment *blueSegment = [[LMBeamSegment alloc] init];
        blueSegment.lazer=self;
        blueSegment.maxLength=beamPower;
        blueSegment.startAngle=self.angle+WHITE_SPREAD;
        blueSegment.startPoint=CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
        blueSegment.color=ColorBlue;
        blueSegment.startObjects=[NSSet setWithObject:self];
        blueSegment.superposition=startPower/3;
        
        LMBeamSegment *redSegment = [[LMBeamSegment alloc] init];
        redSegment.lazer=self;
        redSegment.maxLength=beamPower;
        redSegment.startAngle=self.angle-WHITE_SPREAD;
        redSegment.startPoint=CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
        redSegment.color=ColorRed;
        redSegment.startObjects=[NSSet setWithObject:self];
        redSegment.superposition=startPower/3;
        
        self.beamSegments=[self.beamSegments setByAddingObjectsFromSet:[blueSegment go:allObjects]];
        self.beamSegments=[self.beamSegments setByAddingObjectsFromSet:[redSegment go:allObjects]];
    }
    
    
    //set activations
    int finalActivatedThingsCount = 0;
    for (LMBeamSegment *beamSegment in self.beamSegments) {
        NSSet *activated = [beamSegment activatedObjects];
        finalActivatedThingsCount+=activated.count;
        
        for (LMObject <LMActivatibleObject> *object in activated) {
            [object addActivation:beamSegment.superposition/activated.count];
            /*if (!self.delegate.calculating) {
                NSLog(@"object is activated:%g", object.activations);
            }*/
        }
        for (LMObject *objectTouched in beamSegment.endObjects) {
            if ([objectTouched isKindOfClass:[LMMirror class]] && ![beamSegment bounceOffObject:objectTouched] && self.color<objectTouched.color) {
                [(LMMirror *)objectTouched overload:beamSegment.superposition];
            }
        }
    }
    /*
    if (!self.delegate.calculating && self.color==590 && initialActivatedThingsCount==0 && finalActivatedThingsCount==1) {
        NSLog(@"initial beams:%@. Final Beams:%@", initialBeams, self.beamSegments);
    }
    if (!self.delegate.calculating && self.color==590 && initialActivatedThingsCount==1 && finalActivatedThingsCount==0) {
        NSLog(@"initial beams:%@. Final Beams:%@", initialBeams, self.beamSegments);
    }
    */
    /*if (!self.delegate.calculating && initialActivatedThingsCount!=finalActivatedThingsCount) {
        [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_UPDATE_CHANGING object:self];
    }*/
}

- (double)activationPower {
    return MAX(MIN(self.activations, 1),0);
}
 
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    CGPoint center = CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    *end1 = center;
    double protrusion = LAZER_PROTRUSION + LAZER_RADIUS;
    *end2 = CGPointMake(center.x+protrusion*cos(self.angle), center.y+protrusion*sin(self.angle));
    return LAZER_THICKNESS;
}
    
- (CGPoint)pointWhereBeamHits:(LMGBeamRay)beam {
    CGPoint beamStart = beam.start;
    CGPoint beamEnd = endOfBeam(beam);
    
    CGPoint intersectCircularPart = intersectionOfSegmentAndCircle(beamStart, beamEnd, CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5), LAZER_RADIUS);
    
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessWithEndpoints:&start :&end];
    
    CGPoint intersectRectangularPart = intersectionOfRectangleWithBeam(start, end, thickness, beam);
    
    if (CGPointEqualToPoint(intersectCircularPart, CGPointZero)) {
        return intersectRectangularPart;
    } else if (CGPointEqualToPoint(intersectRectangularPart, CGPointZero)) {
        return intersectCircularPart;
    }//return closest to beam start
    return CGPointDistance(beamStart, intersectCircularPart)<CGPointDistance(beamStart, intersectRectangularPart) ? intersectCircularPart : intersectRectangularPart;
}

- (void)addActivation:(double)activation {
    self.activations+=activation;
}
- (void)removeActivation:(double)activation {
    self.activations-=activation;
}

- (BOOL)isOn {
    return self.activations>0;
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation||OrientationTopLeft==orientation||OrientationTopRight==orientation||OrientationBottomLeft==orientation||OrientationBottomRight==orientation) {
        super.orientation=orientation;
    }
    if (orientation==OrientationRight) {
        self.angle=0;
    }
    if (orientation==OrientationLeft) {
        self.angle=M_PI;
    }
    if (orientation==OrientationUp) {
        self.angle = 3*M_PI/2;
    }
    if (orientation==OrientationDown) {
        self.angle=M_PI/2;
    }
    if (orientation==OrientationBottomLeft) {
        self.angle=3*M_PI/4;
    }
    if (orientation==OrientationBottomRight) {
        self.angle=M_PI/4;
    }
    if (orientation==OrientationTopLeft) {
        self.angle=5*M_PI/4;
    }
    if (orientation==OrientationTopRight) {
        self.angle=7*M_PI/4;
    }
}

- (void)turnOff {
    self.activations--;
}

- (void)setAngle:(double)angle {
    while (angle>2*M_PI) {
        angle-=2*M_PI;
    }
    while (angle<0) {
        angle+=2*M_PI;
    }
    _angle=angle;
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color {
    if (self=[super initWithLocationX:x y:y atOrientation:orientation withColor:color]) {
        if (self.color==ColorRed) {
            self.activations=1;
        }
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    LMLazer *lazer = [super copyWithZone:zone];
    lazer.angle=self.angle;
    lazer.activations=self.activations;
    return lazer;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.angle=[aDecoder decodeDoubleForKey:@"angle"];
        //self.pointList = [aDecoder decodeObjectForKey:@"pointList"];
        //self.objectTouched=[aDecoder decodeObjectForKey:@"touched"];
        self.activations=[aDecoder decodeDoubleForKey:@"activations"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeDouble:self.angle forKey:@"angle"];
    //[aCoder encodeObject:self.pointList forKey:@"pointList"];
    //[aCoder encodeObject:self.objectTouched forKey:@"touched"];;
    [aCoder encodeDouble:self.activations forKey:@"activations"];
}

- (NSString *)description {
    return [super.description stringByAppendingFormat:@" on:%g", self.activations];
}
    
@end

@implementation LMBeamSegment

- (NSSet *)go:(NSOrderedSet *)allObjects {
    NSMutableSet *repository = [NSMutableSet set];
    [self go:allObjects repository:repository];
    return [repository copy];
}

//calculates all branching beam segments and stores them in repository. This is a recursive function
- (void)go:(NSOrderedSet *)allObjects repository:(NSMutableSet *)repository {
    //if self.superposition is 0, don't do anything
    if (!self.superposition) {
        return;
    }
    //first make sure repository contains self.
    [repository addObject:self];
    //now calculate endpoint and object hit.
    //find intersection objects and endpoint
    [self calculateEndOfBeamFromObjects:allObjects];
    
    //only branch off if object was hit. otherwise, fizzle out.
    if (self.endObjects) {
        //this is the (indirect) recursive part
        //reflect
        [self branchInDirection:[self reflectAngle] superposition:[self superpositionForReflecting] objects:allObjects repository:repository];
        //transmit
        [self branchInDirection:self.startAngle superposition:[self superpositionForTransmitting] objects:allObjects repository:repository];
        //absorb the rest (don't do anything)
    }
}

#define MIN_LENGTH .001
- (void)branchInDirection:(double)angle superposition:(double)superposition objects:(NSOrderedSet *)allObjects repository:(NSMutableSet *)repository {
    if (self.length<MIN_LENGTH) {//if length is really small, the beam is probably not going anywhere
        return;
    }
    if (superposition) {//if no superposition, don't do anything
        //create new beam segment with initial conditions.
        LMBeamSegment *branchedBeam = [[self.class alloc] init];
        branchedBeam.superposition = superposition;
        branchedBeam.startAngle=angle;
        branchedBeam.startObjects = self.endObjects;
        branchedBeam.startPoint=self.endPoint;
        branchedBeam.maxLength=self.maxLength-self.length;
        branchedBeam.color=self.color;
        branchedBeam.lazer=self.lazer;
        //recurse to use beam
        [branchedBeam go:allObjects repository:repository];
    }
}

//find chance of transmitting through endObjects
- (double)superpositionForTransmitting {
    BOOL anyTransmit = NO;
    BOOL anyAbsorb = NO;
    BOOL onlyPartialTransmission = YES;
    double partialness = 1;
    for (LMObject *obj in self.endObjects) {
        double presence = 1;
        if ([obj respondsToSelector:@selector(presence)]) {
            presence = [(LMMirror *)obj presence];
        }
        BOOL bouncy = [self bounceOffObject:obj];
        BOOL reflectsAndTransmits = [obj reflectsAndTransmitsLazer:self.lazer];
        anyAbsorb = anyAbsorb || (!bouncy && ![obj isTransparent] && ![obj isTranslucent] && !reflectsAndTransmits);
        anyTransmit = anyTransmit || reflectsAndTransmits || (!bouncy && ([obj isTransparent]||[obj isTranslucent]));
        if (reflectsAndTransmits || (!bouncy && [obj isTranslucent])) {
            if (presence<1) {
                partialness=MIN(1-presence,partialness);//if it's only 90% there, transmit 10%
                //holy crap that effect looks so cool
            } else {
                partialness=MIN(.5,partialness);
            }
        } else {
            onlyPartialTransmission = NO;
        }
    }
    if (!anyTransmit || anyAbsorb) return 0;
    if (onlyPartialTransmission) return self.superposition*partialness;
    return self.superposition;
}

//only one angle for reflecting, so only one possible way to go when reflecting, even off multiple objects
//notice the "reflecting" part. returns 0 if shouldn't reflect at all.
//this is calculating using only the endObjects
//returns an absolute superposition, relative to self.superposition
- (double)superpositionForReflecting {
    //only go through objects once. find out all about the set.
    BOOL anyReflect = NO;//if none reflect, retval is 0
    BOOL anyAbsorb = NO;//if any absorb, retval is 0
    BOOL onlyPartialReflection = YES;//if reflection is only partial, retval is 1/2
    double reflectivity = 0;
    for (LMObject *obj in self.endObjects) {
        double presence = 1;
        if ([obj respondsToSelector:@selector(presence)]) {
            presence = [(LMMirror *)obj presence];
        }
        BOOL bouncy = [self bounceOffObject:obj];
        anyReflect = anyReflect || bouncy;
        anyAbsorb = anyAbsorb || (!bouncy && ![obj isTransparent] && ![obj isTranslucent]);
        if ([obj reflectsAndTransmitsLazer:self.lazer]) {
            if (presence<1) {
                reflectivity=MAX(presence,reflectivity);
            } else {
                reflectivity=MAX(.5,reflectivity);
            }
        } else {
            onlyPartialReflection=NO;
        }
    }
    if (!anyReflect || anyAbsorb) return 0;
    if (onlyPartialReflection) return self.superposition*reflectivity;
    //some of them reflect completely and none absorb. therefore we have complete reflection
    return self.superposition;
}

- (BOOL)bounceOffObject:(LMObject *)object {
    return self.color==object.color||(object.color==ColorLightGray)||(object.color==ColorWhite);
}

//bounce an angle off of many objects at once
//returns final angle
//uses endobjects, endpoint, and startangle
- (double)reflectAngle {
    //remove duplicates, a and a should not exist together
    NSMutableSet *angles = [NSMutableSet setWithCapacity:self.endObjects.count];
    for (LMObject *object in self.endObjects) {
        [angles addObject:@([object reflectingAngleAtPoint:self.endPoint])];
    }
    
    double angle = self.startAngle;
    for (NSNumber *angleNumber in angles) {
        CGFloat bounceAngle = [angleNumber floatValue];
        CGFloat difference = angle-bounceAngle;
        angle = bounceAngle-difference;
    }
    
    return angle;
}

//finds endObjects and endPoint
//this method should only be called from one place but for historical reasons (i don't want to rewrite and re-debug it) it is its own separate method
//ignore startObjects when finding endpoint and endobject
//if beam fizzles out first, set the endpoint but return nil
- (void)calculateEndOfBeamFromObjects:(NSOrderedSet *)allObjects {
    
    LMGBeamRay beam = beamRayMake(self.startPoint, self.startAngle);
    
    NSMutableSet *objectsTouched = [NSMutableSet setWithCapacity:allObjects.count];
    LMObject *touchedClosest;
    CGPoint pointOfTouch;
    CGFloat distanceToTouch = self.maxLength;//for any closer touches, reset this number
    //if touchedClosest is nil by the end, nothing has been hit. it fizzled out first
    
    for (LMObject *object in allObjects) {
        if (![self.startObjects containsObject:object]) {
            CGPoint point = [object pointWhereBeamHits:beam];
            if (point.x||point.y) {
                //touched object
                //calculate distance between this new object and the beam start
                CGFloat newDistance = CGPointDistance(point, beam.start);
                if (newDistance<=self.maxLength) {//distance to object must be smaller than max length for it to be considered at all
                    
                    CGFloat difference = distanceToTouch-newDistance;
                    
                    //if the distances are almost equal, add this one to the set
                    if (ABS(difference)<UNCHECKED_BOUNCE_DISTANCE) {
                        [objectsTouched addObject:object];
                    } else if (difference>0 && objectsTouched.count) { //reset. i've found something closer
                        [objectsTouched removeAllObjects];
                    }
                    
                    //if it's closer than the previous one, this is the better intersection
                    if (difference>0) {
                        distanceToTouch = newDistance;
                        
                        touchedClosest=object;
                        [objectsTouched addObject:object];
                        pointOfTouch=point;
                    }
                }
            }
        }
    }
    
    if (!touchedClosest) {//did not touch. calculate point where fizzled out.
        objectsTouched=nil;
        pointOfTouch=CGPointMake(self.startPoint.x+self.maxLength*cos(self.startAngle), self.startPoint.y+self.maxLength*sin(self.startAngle));
    }
    self.endPoint=pointOfTouch;
    self.endObjects=objectsTouched;
    _activatedObjects=nil;
}

- (double)length {
    return CGPointDistance(self.startPoint, self.endPoint);
}

@synthesize activatedObjects=_activatedObjects;
- (NSSet *)activatedObjects {
    if (!_activatedObjects) {
        NSMutableSet *activated = [NSMutableSet setWithCapacity:self.endObjects.count];
        for (LMObject *touched in self.endObjects) {
            if (![self bounceOffObject:touched] && ![touched isTransparent] && ![touched isTranslucent] && [touched conformsToProtocol:@protocol(LMActivatibleObject)]) {
                [activated addObject:touched];
            }
        }
        _activatedObjects=[activated copy];
    }
    return _activatedObjects;
}

@end
