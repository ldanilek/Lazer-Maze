//
//  LMGame.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMGame.h"

#import "LMObject.h"
#import "LMWallSegment.h"
#import "LMLazer.h"
#import "LMMirror.h"
#import "LMButton.h"
#import "LMGoal.h"
#import "LMDoor.h"

#import "LMLevel.h"

@interface LMGame ()

@property (strong, nonatomic) NSMutableSet *goalsActivatedRecently;

@end

@implementation LMGame

- (NSMutableSet *)goalsActivatedRecently {
    if (!_goalsActivatedRecently) {
        _goalsActivatedRecently=[NSMutableSet set];
    }
    return _goalsActivatedRecently;
}

- (BOOL)nextLevelExists {
    if (self.levelType==LMLevelClear) {
        return self.levelIndex<MAX_CLEAR_LEVEL;
    } else {
        return self.levelIndex<MAX_LEVEL;
    }
}

@synthesize calculating=_calculating;

- (NSSet *)lazersPoweringObject:(LMObject *)object {
    NSMutableSet *repository = [NSMutableSet set];
    [self lazersPoweringObject:object repository:repository];
    return [repository copy];
}

- (void)lazersPoweringObject:(LMObject *)object repository:(NSMutableSet *)repository {
    //find all objects that power this single object
    //object can be activatible or linkable or button
    //object can be powered by a button or a lazer
    //if lazer is red or unpowered, nothing is found activating it, so that is the base case
    //to increase performance, maybe I should explicitly check if an object, lazer, or button is activated before looping through all buttons and lazers
    
    //doors, lazers can be activated by buttons
    if ([object isKindOfClass:[LMDoor class]] || [object isKindOfClass:[LMLazer class]]) {
        for (LMButton *button in self.buttons) {
            //for some reason, containsObject: doesn't work. I wonder why not. Oh well. This is a workaround
            for (LMObject <LMLinkableObject> * linked in button.linkedObjects) {
                if ([linked isEqual:object]) {
                    [self lazersPoweringObject:button repository:repository];//if not powered, this goes nowhere
                    break;
                }
            }
        }
    }
    
    //buttons can be activated by lazers. do not say that doors are activated by lazers even if they're directly touching
    if ([object isKindOfClass:[LMButton class]]) {
        for (LMLazer *lazer in self.lazers) {
            NSSet *beams = lazer.beamSegments;
            for (LMBeamSegment *beam in beams) {
                if ([[beam activatedObjects] containsObject:object]) {
                    if (![repository containsObject:lazer]) {
                        [repository addObject:lazer];
                        [self lazersPoweringObject:lazer repository:repository];
                    }
                }
            }
        }
    }
}

- (void)deselectObject:(LMObject<LMSelectableObject> *)obj {
    if (obj==self.selectedObject) {
        self.selectedObject=nil;
        //[[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_UPDATE_CHANGING object:self];
    }
}

- (void)setChallengeActive:(BOOL)challengeActive {
    if (_challengeActive!=challengeActive) {
        _challengeActive=challengeActive;
        [[NSNotificationCenter defaultCenter] postNotificationName:NOTIFICATION_CHALLENGE_CHANGED object:self];
    }
}

//after checking, then sets challengeActive, but only if complete.
- (BOOL)gameComplete {
    for (LMGoal *goal in self.goals) {
        if (![goal isActivated]) {
            return NO;
        }
    }
    
    if ([self.challenge isEqualToString:CHALLENGE_RIGHT_ANGLES]) {
        self.challengeActive=YES;
        for (LMLazer *lazer in self.lazers) {
            if (lazer.isOn) {
                self.challengeActive=self.challengeActive&&isRightAngle(lazer.angle);
            }
        }
        for (LMMirror *mirror in self.mirrors) {
            self.challengeActive=self.challengeActive&&isRightAngle(mirror.angle+M_PI/4);
        }
    }
    
    return YES;
}

- (void)updateDueToChanges {
    NSMutableSet *activatedGoals = [NSMutableSet set];
    for (LMGoal *goal in self.goals) {
        if ([goal isActivated]) {
            [activatedGoals addObject:goal];
        }
    }
    for (LMLazer *lazer in self.lazers) {
        lazer.delegate=self;
        [lazer recalculateBeamSegmentsWithObjects:self.allObjects gameType:self.levelType];
    }
    //reset all activations on buttons, goals
    for (LMObject <LMActivatibleObject> *activatible in self.allObjects) {
        if ([activatible conformsToProtocol:@protocol(LMActivatibleObject)]) {
            [activatible removeActivation:activatible.activations];
            for (LMLazer *lazer in self.lazers) {
                for (LMBeamSegment *beamSegment in lazer.beamSegments) {
                    if ([[beamSegment activatedObjects] containsObject:activatible]) {
                        [activatible addActivation:beamSegment.superposition];
                    }
                }
            }
            if ([activatible isKindOfClass:[LMGoal class]] && [activatible isActivated] && ![activatedGoals containsObject:activatible]) {
                [[NSNotificationCenter defaultCenter] postNotificationName:GOAL_ACTIVATED_NOTIFICATION object:activatible];
            }
        }
    }
}

- (BOOL)updateDoors:(double)timestep {
    BOOL moved = NO;
    for (LMDoor *door in self.doors) {
        door.delegate=self;
        moved = [door move:timestep] || moved;//order matters here. all doors should move even if the ones before them did not.
    }
    if (moved) [self updateDueToChanges];
    return moved;
}

- (LMLevelType)levelType {
    return self.level.levelType;
}

- (void)setLevelType:(LMLevelType)levelType {
    if (levelType!=self.level.levelType) {
        self.level = [[LMLevel alloc] initWithLevel:self.levelIndex type:levelType];
    }
}

- (void)setLevelIndex:(int)levelIndex {
    if (levelIndex!=self.level.levelIndex) {
        self.level = [[LMLevel alloc] initWithLevel:levelIndex type:self.levelType];
    }
}

- (int)levelIndex {
    return self.level.levelIndex;
}

- (void)destroyObject:(LMObject *)object {
    NSMutableSet *mutableObjects;
    if ([object isKindOfClass:[LMMirror class]]) {
        mutableObjects = [self.mirrors mutableCopy];
    } else if ([object isKindOfClass:[LMLazer class]]) {
        mutableObjects = [self.lazers mutableCopy];
    } else if ([object isKindOfClass:[LMWallSegment class]]) {
        mutableObjects = [self.walls mutableCopy];
    }
    [mutableObjects removeObject:object];
    if ([object isKindOfClass:[LMMirror class]]) {
        self.mirrors = [mutableObjects copy];
    } else if ([object isKindOfClass:[LMLazer class]]) {
        self.lazers = [mutableObjects copy];
    } else if ([object isKindOfClass:[LMWallSegment class]]) {
        self.walls = [mutableObjects copy];
    }
    if ([object isEqual:self.selectedObject]) {
        self.selectedObject=nil;
    }
    [self updateDueToChanges];
}

- (void)createObject:(LMObject *)object {
    NSMutableSet *mutableObjects;
    if ([object isKindOfClass:[LMMirror class]]) {
        mutableObjects = [self.mirrors mutableCopy];
    } else if ([object isKindOfClass:[LMLazer class]]) {
        mutableObjects = [self.lazers mutableCopy];
    } else if ([object isKindOfClass:[LMWallSegment class]]) {
        mutableObjects = [self.walls mutableCopy];
    }
    [mutableObjects addObject:object];
    if ([object isKindOfClass:[LMMirror class]]) {
        self.mirrors = [mutableObjects copy];
    } else if ([object isKindOfClass:[LMLazer class]]) {
        self.lazers = [mutableObjects copy];
    } else if ([object isKindOfClass:[LMWallSegment class]]) {
        self.walls = [mutableObjects copy];
    }
}

- (void)setSelectedObject:(LMObject <LMSelectableObject> *)selectedObject {
    if (!selectedObject || ([selectedObject isKindOfClass:[LMObject class]]&&[selectedObject conformsToProtocol:@protocol(LMSelectableObject)])) {
        _selectedObject=selectedObject;
    }
}

- (NSOrderedSet *)allObjects {
    if (!_allObjects) {
        _allObjects = [NSOrderedSet orderedSetWithArray:[[[[[[self.walls array] arrayByAddingObjectsFromArray:[self.lazers array]] arrayByAddingObjectsFromArray:[self.mirrors array]] arrayByAddingObjectsFromArray:[self.buttons array]] arrayByAddingObjectsFromArray:[self.goals array]] arrayByAddingObjectsFromArray:[self.doors array]]];
    }
    return _allObjects;
}

- (NSOrderedSet *)selectableObjects {
    NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
        return [evaluatedObject conformsToProtocol:@protocol(LMSelectableObject)];
    }];
    return [NSOrderedSet orderedSetWithArray:[[self.allObjects array] filteredArrayUsingPredicate:predicate]];
}

- (void)objectsChanged {
    self.allObjects=nil;
}

@synthesize mirrors=_mirrors, lazers=_lazers, walls=_walls, doors=_doors, allObjects=_allObjects;

- (void)setDoors:(NSOrderedSet *)doors {
    [self objectsChanged];
    _doors=doors;
}

- (void)setMirrors:(NSOrderedSet *)mirrors {
    [self objectsChanged];
    _mirrors=mirrors;
}

- (void)setLazers:(NSOrderedSet *)lazers {
    [self objectsChanged];
    _lazers=lazers;
}

- (void)setWalls:(NSOrderedSet *)walls {
    _walls=walls;
    [self objectsChanged];
}

- (NSOrderedSet *)doors {
    if (!_doors) {
        _doors = [self.level doors];
    }
    return _doors;
}

- (NSOrderedSet *)mirrors {
    if (!_mirrors) {
        _mirrors = [self.level mirrors];
    }
    return _mirrors;
}

- (NSOrderedSet *)walls {
    if (!_walls) {
        _walls = [self.level walls];
    }
    return _walls;
}

- (NSOrderedSet *)lazers {
    if (!_lazers) {
        _lazers = [self.level lazers];
    }
    return _lazers;
}

- (NSOrderedSet *)buttons {
    if (!_buttons) {
        _buttons = [self.level buttons];
    }
    return _buttons;
}

- (NSOrderedSet *)goals {
    if (!_goals) {
        _goals = [self.level goals];
    }
    return _goals;
}

- (void)changeAngleTo:(double)angle {
    if (![self gameComplete] && [self.selectedObject respondsToSelector:@selector(setAngle:)]) {
        [(LMLazer *)self.selectedObject setAngle:angle];
        [self updateDueToChanges];
    }
}

- (void)changeAngleBy:(double)angleChange {
    if (![self gameComplete] && [self.selectedObject respondsToSelector:@selector(setAngle:)]) {
        [(LMLazer *)self.selectedObject setAngle:[(LMLazer *)self.selectedObject angle]+angleChange];
        [self updateDueToChanges];
    }
}

- (void)changePointTo:(CGPoint)centerPoint {
    if (![self gameComplete] && [self.selectedObject respondsToSelector:@selector(setCenterPoint:)]) {
        [(LMMirror *)self.selectedObject setCenterPoint:centerPoint];
        [self updateDueToChanges];
    }
}

//all goals must be activated within this amount of time
#define FINISH_TOGETHER_LEEWAY .4

- (void)removeGoalFromRecent:(LMGoal *)goal {
    [self.goalsActivatedRecently removeObject:goal];
}

//check challenge FINISH_TOGETHER
- (void)goalActivated:(NSNotification *)note {
    if ([self.challenge isEqualToString:CHALLENGE_FINISH_TOGETHER]) {
        LMGoal *goal = note.object;
        [self.goalsActivatedRecently addObject:goal];
        if ([self gameComplete]) {
            NSLog(@"goals activated recently:%@", self.goalsActivatedRecently);
            self.challengeActive = [[self.goalsActivatedRecently copy] isEqualToSet:[self.goals set]];
        }
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(removeGoalFromRecent:) object:goal];
        [self performSelector:@selector(removeGoalFromRecent:) withObject:goal afterDelay:FINISH_TOGETHER_LEEWAY];
    }
}

- (id)init {
    if (self=[super init]) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(goalActivated:) name:GOAL_ACTIVATED_NOTIFICATION object:nil];
    }
    return self;
}

//shallow copy
- (id)copyWithZone:(NSZone *)zone {
    //don't just reload from level
    LMGame *game = [[self.class alloc] init];
    //game
    return game;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.goals=[aDecoder decodeObjectForKey:@"goals"];
        self.lazers=[aDecoder decodeObjectForKey:@"lazers"];
        self.buttons=[aDecoder decodeObjectForKey:@"buttons"];
        self.walls=[aDecoder decodeObjectForKey:@"walls"];
        self.mirrors=[aDecoder decodeObjectForKey:@"mirrors"];
        self.doors=[aDecoder decodeObjectForKey:@"doors"];
        self.selectedObject=[aDecoder decodeObjectForKey:@"selected"];
        self.levelIndex=(int)[aDecoder decodeIntegerForKey:@"levelIndex"];
        self.levelType=(LMLevelType)[aDecoder decodeIntegerForKey:@"levelType"];
        self.challengeActive = [aDecoder decodeBoolForKey:@"challengeActive"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.goals forKey:@"goals"];
    [aCoder encodeObject:self.lazers forKey:@"lazers"];
    [aCoder encodeObject:self.buttons forKey:@"buttons"];
    [aCoder encodeObject:self.walls forKey:@"walls"];
    [aCoder encodeObject:self.doors forKey:@"doors"];
    [aCoder encodeObject:self.mirrors forKey:@"mirrors"];
    [aCoder encodeObject:self.selectedObject forKey:@"selected"];
    [aCoder encodeInteger:self.levelIndex forKey:@"levelIndex"];
    [aCoder encodeInteger:self.levelType forKey:@"levelType"];
    [aCoder encodeBool:self.challengeActive forKey:@"challengeActive"];
}

- (NSString *)challenge {
    return [self.level challenge];
}

- (void)resetChallenge {
    self.challengeActive = ![self.challenge isEqualToString:CHALLENGE_NONE];
}

- (void)resetGame {
    [self.level resetLevel];
    self.selectedObject=nil;
    self.walls=nil;
    self.goals=nil;
    self.mirrors=nil;
    self.lazers=nil;
    self.buttons=nil;
    self.doors=nil;
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    self.goalsActivatedRecently=nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
