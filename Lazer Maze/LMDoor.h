//
//  LMDoor.h
//  Lazer Maze
//
//  Created by Lee Danilek on 6/26/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@class LMDoor;
//this protocol is so the door can tell the game to move everything
@protocol LMDoorDelegate <NSObject>

- (void)updateDueToChanges;//this must be called directly to do calculations with the results
@property LMDoor *calculating;//do not update UI.
- (NSSet *)lazersPoweringObject:(LMObject *)object;

@end

@interface LMDoor : LMObject <LMLinkableObject>

@property (nonatomic, weak) id <LMDoorDelegate> delegate;

@property (nonatomic) double angle;//this is the most important part, for drawing, collisions, etc. Stored orientation doesn't do anything.
//angle is set by the setOrientation method.
@property (nonatomic, readonly, getter = isActivated) BOOL activated;

- (void)open;
- (void)close;

@property (nonatomic, readonly) LMOrientation hinge;

//these values are set on init
@property (nonatomic, readonly) double minAngle;
@property (nonatomic,readonly) double maxAngle;
@property (nonatomic, readonly) double angleDirection;//1 or -1

- (double)activationPower;//activations limited to between 0 and 1

//returns YES if door moves
- (BOOL)move:(double)timestep;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation openOrientation:(LMOrientation)open withColor:(LMColor)color;//designated initializer

@end
