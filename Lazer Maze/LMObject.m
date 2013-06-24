//
//  LMObject.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@implementation LMObject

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

- (BOOL)isEqual:(LMObject *)object {
    return [object isMemberOfClass:[self class]]&&self.location.horizontalIndex==object.location.horizontalIndex&&self.location.verticalIndex==object.location.verticalIndex&&self.orientation==object.orientation&&self.color==object.color;
}

- (NSUInteger)hash {
    return self.location.horizontalIndex^self.location.verticalIndex^self.orientation^self.color^[NSStringFromClass(self.class) hash];
}

@end
