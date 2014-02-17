//
//  LMDoor.h
//  Lazer Maze
//
//  Created by Lee Danilek on 6/26/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMDoor : LMObject <LMLinkableObject>

@property (nonatomic) double angle;//this is the most important part, for drawing, collisions, etc. Stored orientation doesn't get anything.
//angle is set by the setOrientation method.
@property (nonatomic, readonly, getter = isActivated) BOOL activated;

- (void)open;
- (void)close;

@property (nonatomic, readonly) LMOrientation hinge;

//these values are set on init
@property (nonatomic, readonly) double minAngle;
@property (nonatomic,readonly) double maxAngle;
@property (nonatomic, readonly) double angleDirection;//1 or -1

//returns YES if door moves
- (BOOL)move:(double)timestep;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation openOrientation:(LMOrientation)open withColor:(LMColor)color;//designated initializer

@end
