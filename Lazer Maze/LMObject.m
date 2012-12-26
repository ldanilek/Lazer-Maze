//
//  LMObject.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@implementation LMObject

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

- (void)changed {
    [[NSNotificationCenter defaultCenter] postNotificationName:LMObjectDidChangeNotification object:self];
}

- (void)setLocation:(LMLocation)location {
    _location=location;
    [self changed];
}

- (void)setOrientation:(LMOrientation)orientation {
    _orientation=orientation;
    [self changed];
}

- (void)setColor:(LMColor)color {
    _color=color;
    [self changed];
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
    return [NSString stringWithFormat:@"Object at (%u, %u) orientation:%d color:%d", self.location.horizontalIndex, self.location.verticalIndex, self.orientation, self.color];
}

@end
