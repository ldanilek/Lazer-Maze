//
//  LMLazer.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMLazer : LMObject <LMSelectableObject, LMLinkableObject, NSCopying>

//like a cookie!
- (BOOL)beamOverlapsWith:(LMLazer *)otherLazer;

//a beam is represented by NSArrays of LMPoints
- (NSArray *)beamPointsWithObjects:(NSOrderedSet *)objects gameType:(int)gameType;
- (NSArray *)superPositionBeamLists:(NSOrderedSet *)objects gameType:(int)gameType;//a lazer can have multiple superposition beams. This is an array of them.

@property (nonatomic) double angle;
@property (atomic) double activations;//if activated by 2 fully pressed buttons, this will be 2. lazer is only on if this is 0
@property (readonly, nonatomic, getter = isOn) BOOL on;

@property (nonatomic, weak) id <LMActivatibleObject> objectTouched;//button or goal
    
@property (nonatomic, strong) NSArray *pointList;
    
- (BOOL)color:(LMColor)color bounceOffColor:(LMColor)objectColor;

@end
