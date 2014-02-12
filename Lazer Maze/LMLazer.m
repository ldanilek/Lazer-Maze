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

#define LAZER_RADIUS .2
#define LAZER_PROTRUSION 4./32
#define LAZER_THICKNESS 6./32

#define UNCHECKED_BOUNCE_DISTANCE 0.5/32 //this is the maximum distance between points of intersection

@interface LMLazer ()

@end

@implementation LMLazer
    
- (BOOL)beamOverlapsWith:(LMLazer *)otherLazer {
    NSArray *pointList = self.pointList;
    NSArray *otherPointList = otherLazer.pointList;
    for (int pointIndex=0; pointIndex+1<pointList.count; pointIndex++) {
        CGPoint a = [(LMPoint *)pointList[pointIndex] point];
        CGPoint b = [(LMPoint *)pointList[pointIndex+1] point];
        for (int otherPointIndex=0; otherPointIndex+1<otherPointList.count; otherPointIndex++) {
            CGPoint c = [(LMPoint *)otherPointList[otherPointIndex] point];
            CGPoint d = [(LMPoint *)otherPointList[otherPointIndex+1] point];
            CGPoint intersection = intersectionOfSegments(a, b, c, d);
            if (intersection.x || intersection.y) {
                return YES;
            }
        }
    }
    return NO;
}
    
- (void)setObjectTouched:(id)objectTouched {
    if (objectTouched!=_objectTouched) {
        [_objectTouched removeActivation:self.activations];
        _objectTouched=objectTouched;
        [objectTouched addActivation:self.activations];
    }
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
    
- (BOOL)color:(LMColor)color bounceOffColor:(LMColor)objectColor {
    return color==objectColor||(objectColor==ColorLightGray)||(objectColor==ColorWhite);
}
    
    //bounce an angle off of many objects at once
- (double)reflectAngle:(double)angle offObjects:(NSSet *)objects atPoint:(CGPoint)point {
    //remove duplicates, a and a should not exist together
    NSMutableSet *angles = [NSMutableSet setWithCapacity:objects.count];
    for (LMObject *object in objects) {
        [angles addObject:[NSNumber numberWithDouble:[object reflectingAngleAtPoint:point]]];
    }
    
    for (NSNumber *angleNumber in angles) {
        CGFloat bounceAngle = [angleNumber floatValue];
        CGFloat difference = angle-bounceAngle;
        angle = bounceAngle-difference;
    }
    
    return angle;
}
    
#define YELLOW_POWER 8
#define BLUE_POWER 11
#define GREEN_POWER 9
#define ORANGE_POWER 7
#define RED_POWER 5

//array of @[beamPoints, superposition]'s
- (NSArray *)superPositionBeamLists:(NSOrderedSet *)objects gameType:(int)gameType {
    //uses function beamPointsWithObjects:gameType
}
    
- (NSArray *)beamPointsWithObjects:(NSOrderedSet *)objects gameType:(int)gameType {
    if (!self.isOn) {
        self.pointList=nil;
        return nil;
    }
    CGPoint center = CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5);
    double radius = LAZER_RADIUS;
    double protrusion = LAZER_PROTRUSION;
    protrusion+=radius+.02;//add protrusion and a bit (so lazer doesn't bounce off itself)
    center.x+=protrusion*cos(self.angle);
    center.y+=protrusion*sin(self.angle);
    CGFloat startAngle = self.angle;
    BOOL noObjectTouched = YES;
    NSMutableArray *list = [NSMutableArray array];
    [list addObject:[LMPoint point:center]];
    CGPoint rayStart = center;
    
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
            
            default:
            NSLog(@"No Such Lazer Color");
            abort();
        }
    } else if (gameType==LMLevelClear) {
        beamPower = 50;
    }
    BOOL shouldContinue = gameType==LMLevelClear;
    
    
    CGFloat angle = startAngle;
    LMColor lazerColor = self.color;
    
    //implement ray casting
    while (beamPower>0) { //still have power. power can be removed by distance and absorbtion
        
        //make a ray
        LMGBeamRay ray = beamRayMake(rayStart, angle);
        CGPoint intersection;
        CGPoint rayEnd = rayStart;
        CGFloat distance; //distance between rayStart and rayEnd
        NSSet *objectsTouched = [self objectsTouchedByBeam:ray atPoint:&intersection objects:objects];
        LMObject *objectTouched = [objectsTouched anyObject];
        
        if (objectTouched) {
            //find distance between intersection and rayStart
            CGFloat distanceToIntersection = CGPointDistance(intersection, rayStart);
            //if this distance is greater than beamPower, go with the end of the beam as determined by beamPower
            if (distanceToIntersection>beamPower && !shouldContinue) {
                //no object was touched (fizzled out first). Stop beam when beamPower is 0
                distance = beamPower;
                
                rayEnd.x+=distance*cosf(angle);
                rayEnd.y+=distance*sinf(angle);
                
            } else { //object was touched
                rayEnd = intersection;
                
                //check if should bounce
                BOOL shouldBounce = YES;
                for (LMObject *maybeBouncyObject in objectsTouched) { //must bounce off all objects touched
                    shouldBounce = shouldBounce && [self color:lazerColor bounceOffColor:maybeBouncyObject.color];
                }
                if (shouldBounce) {
                    distance = distanceToIntersection;
                    //bounce angle off of every object touched
                    angle = [self reflectAngle:angle offObjects:objectsTouched atPoint:intersection];
                    
                } else {
                    //don't bounce, get absorbed
                    distance = beamPower;
                    //absorbtion makes things happen
                    if ([objectTouched conformsToProtocol:@protocol(LMActivatibleObject)]) {
                        noObjectTouched=NO;
                        self.objectTouched = (id <LMActivatibleObject>)objectTouched;
                    }
                    if ([objectTouched isKindOfClass:[LMMirror class]] && lazerColor<objectTouched.color) {
                        [(LMMirror *)objectTouched overload];
                    }
                }
            }
            
        } else {
            //no object was touched. Stop beam when beamPower is 0
            distance = beamPower;
            
            rayEnd.x+=distance*cosf(angle);
            rayEnd.y+=distance*sinf(angle);
        }
        
        //set rayStart and add to array of points
        [list addObject:[LMPoint point:rayEnd]];
        rayStart = rayEnd;
        
        if (objectTouched && beamPower>0) {
            rayStart.y+=UNCHECKED_BOUNCE_DISTANCE * sinf(angle);
            rayStart.x+=UNCHECKED_BOUNCE_DISTANCE * cosf(angle);
            [list addObject:[LMPoint point:rayStart]];
        }
        
        //decrease beamPower by the length of beam used
        beamPower -= distance;
    }
    NSArray *pointList = [list copy];
    self.pointList=pointList;
    
    if (noObjectTouched) {
        self.objectTouched=nil;
    }
    if (gameType==LMLevelFoggy) {
        return pointList;
    }
    return nil;
}
    
    //returns NSSet * of LMObjects and CGPoint * of intersection
- (NSSet *)objectsTouchedByBeam:(LMGBeamRay)beam atPoint:(CGPoint *)outputPoint objects:(NSOrderedSet *)allObjects {
    
    NSMutableSet *objectsTouched = [NSMutableSet setWithCapacity:allObjects.count];
    LMObject *touchedClosest;
    CGPoint pointOfTouch;
    CGFloat distanceToTouch = MAXFLOAT;//big number. for any closer touches, reset this number
    
    for (LMObject *object in allObjects) {
        CGPoint point = [object pointWhereBeamHits:beam];
        if (point.x||point.y) {
            //touched object
            //calculate distance between this new object and the beam start
            CGFloat newDistance = CGPointDistance(point, beam.start);
            
            CGFloat difference = distanceToTouch-newDistance;
            
            //if the distances are almost equal, add both to the set
            if (ABS(difference)<UNCHECKED_BOUNCE_DISTANCE) {
                [objectsTouched addObject:object];
                [objectsTouched addObject:touchedClosest];
            } else if (difference>0 && objectsTouched.count) { //reset
                objectsTouched = [NSMutableSet setWithCapacity:allObjects.count];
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
    *outputPoint=pointOfTouch;
    return objectsTouched;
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

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow||color==ColorOrange||color==ColorGreen) {
        super.color=color;
    }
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
    if (self.activations==0) {
        self.objectTouched=nil;
    }
}

- (void)setAngle:(double)angle {
    while (angle>2*M_PI) {
        angle-=2*M_PI;
    }
    while (angle<0) {
        angle+=2*M_PI;
    }
    _angle=roundAngle(angle);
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
    lazer.pointList=self.pointList;
    lazer.objectTouched=self.objectTouched;
    lazer.activations=self.activations;
    return lazer;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.angle=[aDecoder decodeDoubleForKey:@"angle"];
        self.pointList = [aDecoder decodeObjectForKey:@"pointList"];
        self.objectTouched=[aDecoder decodeObjectForKey:@"touched"];
        self.activations=[aDecoder decodeDoubleForKey:@"activations"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [super encodeWithCoder:aCoder];
    [aCoder encodeDouble:self.angle forKey:@"angle"];
    [aCoder encodeObject:self.pointList forKey:@"pointList"];
    [aCoder encodeObject:self.objectTouched forKey:@"touched"];;
    [aCoder encodeDouble:self.activations forKey:@"activations"];
}

- (NSString *)description {
    return [super.description stringByAppendingFormat:@" on:%d", self.isOn];
}
    
@end
