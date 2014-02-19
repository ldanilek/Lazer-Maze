//
//  LMLazer.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"
#import "LMDoor.h"

@interface LMLazer : LMObject <LMSelectableObject, LMLinkableObject, NSCopying>

- (BOOL)beamOverlapsWith:(LMLazer *)otherLazer;

- (void)recalculateBeamSegmentsWithObjects:(NSOrderedSet *)allObjects gameType:(int)gameType;
@property (strong, nonatomic) NSSet *beamSegments;

@property (nonatomic) double angle;
@property (readonly, nonatomic, getter = isOn) BOOL on;
@property (weak) id <LMDoorDelegate> delegate;

- (double)activationPower;//superposition value. This is the same as activations, but limited to between 0 and 1

@end


//a beam segment is a segment of lazer beam. it knows where it starts, where it ends, and what it actually is.
//given a startpoint and other initial data, a beam zsegment can calculate all subsequent reflecting and branching beams
@interface LMBeamSegment : NSObject/* <NSCoding, NSCopying>*/

//these properties are initial values
@property CGPoint startPoint;
@property double startAngle;
@property (strong) NSSet *startObjects;//object(s) beam starts at. do not interact with this object in any way. ignore intersections with it
@property double superposition;//chance that the path of the beam is valid. this decreases when beams branch or are partially absorbed
@property double maxLength;
@property LMColor color;
@property LMLazer *lazer;

//these properties are calculated by the go: method
@property CGPoint endPoint;
@property (strong) NSSet *endObjects;//object(s) beam ends at. this is the object that might be activated

- (NSSet *)go:(NSOrderedSet *)allObjects;//returns a set of LMBeamSegments branching off from self. includes self in set.

- (double)length;
- (BOOL)bounceOffObject:(LMObject *)object;
@property (nonatomic, strong, readonly) NSSet *activatedObjects;//a subset of endObjects where each object is absorbant and activatible

@end