//
//  LMObject.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@implementation LMPoint

- (id)copyWithZone:(NSZone *)zone {
    LMPoint *point = [[self.class alloc] init];
    point.point=self.point;
    return point;
}
    
+ (LMPoint *)point:(CGPoint)point {
    LMPoint *lmPoint = [[self alloc] init];
    lmPoint.point=point;
    return lmPoint;
}
    
- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super init]) {
        self.point = [(NSValue *)[aDecoder decodeObjectForKey:@"point"] CGPointValue];
    }
    return self;
}
    
- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:[NSValue valueWithCGPoint:self.point] forKey:@"point"];
}

@end

@implementation LMObject

- (int)type {
    static int type=0;
    if (!type) {
        type=rand();
    }
    return type;
}

- (BOOL)reflectsAndTransmitsLazer:(LMObject *)lazer {
    return NO;
}

- (BOOL)isTransparent {
    return NO;
}

- (BOOL)isTranslucent {
    return NO;
}

- (LMPoint *)drawnCenter {
    return [LMPoint point:CGPointMake(self.location.horizontalIndex+.5, self.location.verticalIndex+.5)];
}
    
- (CGFloat)drawnRadius {
    //[NSException raise:@"Must Overwrite" format:@"%s", __PRETTY_FUNCTION__];
    return 0;
}
    
- (CGFloat)highlightRadius {
    //[NSException raise:@"Must Overwrite" format:@"%s", __PRETTY_FUNCTION__];
    return 0;
}
    
- (NSArray *)highlightCorners {
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self highlightedThicknessWithEndpoints:&start :&end];
    CGFloat angle = atan2(start.y-end.y, start.x-end.x)+M_PI_2;
    return @[[LMPoint point:CGPointMake(start.x+thickness*cos(angle)/2, start.y+thickness*sin(angle)/2)], [LMPoint point:CGPointMake(start.x-thickness*cos(angle)/2, start.y-thickness*sin(angle)/2)], [LMPoint point:CGPointMake(end.x-thickness*cos(angle)/2, end.y-thickness*sin(angle)/2)],[LMPoint point:CGPointMake(end.x+thickness*cos(angle)/2, end.y+thickness*sin(angle)/2)]];
}
    
- (NSArray *)drawnCorners {
    //assumes rectangular. overwrite if not rectangular.
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessWithEndpoints:&start :&end];
    if (!thickness) {
        return nil;
    }
    CGFloat angle = atan2(start.y-end.y, start.x-end.x)+M_PI_2;
    return @[[LMPoint point:CGPointMake(start.x+thickness*cos(angle)/2, start.y+thickness*sin(angle)/2)], [LMPoint point:CGPointMake(start.x-thickness*cos(angle)/2, start.y-thickness*sin(angle)/2)], [LMPoint point:CGPointMake(end.x-thickness*cos(angle)/2, end.y-thickness*sin(angle)/2)],[LMPoint point:CGPointMake(end.x+thickness*cos(angle)/2, end.y+thickness*sin(angle)/2)]];
}
    
- (double)reflectingAngleAtPoint:(CGPoint)point {
    //object can be represented by a rectangle with endpoints and thickness
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessWithEndpoints:&start :&end];
    //if the point is within thickness/2 of start or end, object has been hit on the edge
    double maxDistanceToEdge = thickness/2;
    double minDistanceToEndpoint = MIN(CGPointDistance(point, start), CGPointDistance(point, end));
    if (minDistanceToEndpoint<maxDistanceToEdge) {
        return [self reflectingAngle]-M_PI/2;
    } else {
        return [self reflectingAngle];
    }
}
    
- (CGPoint)pointWhereBeamHits:(LMGBeamRay)beam {
    //assume rectangular
    CGPoint start;
    CGPoint end;
    CGFloat thickness = [self thicknessWithEndpoints:&start :&end];
    return intersectionOfRectangleWithBeam(start, end, thickness, beam);
}
    
- (CGFloat)thicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    //[NSException raise:@"Overwrite Required" format:@"%s", __PRETTY_FUNCTION__];
    return 0;
}
- (CGFloat)highlightedThicknessWithEndpoints:(CGPoint *)end1 :(CGPoint *)end2 {
    //[NSException raise:@"Overwrite Required" format:@"%s", __PRETTY_FUNCTION__];
    return 0;
}

- (BOOL)absorbtionDoesSomething {
    return NO;
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation {
    if (self=[self init]) {
        LMLocation location;
        location.horizontalIndex=x;
        location.verticalIndex=y;
        self.location=location;
        self.orientation=orientation;
        self.color=ColorWhite;
    }
    return self;
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color {
    if (self=[self init]) {
        LMLocation location;
        location.horizontalIndex=x;
        location.verticalIndex=y;
        self.location=location;
        self.orientation=orientation;
        self.color=color;
    }
    return self;
}

- (id)init {
    if (self=[super init]) {
        self.shouldDisplay=YES;
    }
    return self;
}

- (double)reflectingAngle {
    [NSException raise:@"Not Reflective" format:@"Object Not Reflective"];
    return 0;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"%@ at (%u, %u) orientation:%d color:%d", NSStringFromClass(self.class), self.location.horizontalIndex, self.location.verticalIndex, self.orientation, self.color];
}

- (id)copyWithZone:(NSZone *)zone {
    LMObject *obj = [[self.class alloc] initWithLocationX:self.location.horizontalIndex y:self.location.verticalIndex atOrientation:self.orientation withColor:self.color];
    return obj;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeInt:self.location.horizontalIndex forKey:@"x"];
    [aCoder encodeInt:self.location.verticalIndex forKey:@"y"];
    [aCoder encodeInt:self.orientation forKey:@"orientation"];
    [aCoder encodeInt:self.color forKey:@"color"];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self initWithLocationX:[aDecoder decodeIntForKey:@"x"] y:[aDecoder decodeIntForKey:@"y"] atOrientation:[aDecoder decodeIntForKey:@"orientation"] withColor:[aDecoder decodeIntForKey:@"color"]]) {
        
    }
    return self;
}

- (BOOL)isEqual:(LMObject *)object {
    return [object isMemberOfClass:[self class]]&&self.location.horizontalIndex==object.location.horizontalIndex&&self.location.verticalIndex==object.location.verticalIndex&&self.orientation==object.orientation&&self.color==object.color;
}

- (NSUInteger)hash {
    return _location.horizontalIndex^_location.verticalIndex^_orientation^_color^self.type;
}

@end
