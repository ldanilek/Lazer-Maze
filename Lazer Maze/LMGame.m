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

@implementation LMGame

- (void)update:(double)timestep {
    for (LMDoor *door in self.doors) {
        [door move:timestep];
    }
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
    if ([self.selectedObject respondsToSelector:@selector(setAngle:)]) {
        [(LMLazer *)self.selectedObject setAngle:angle];
    }
}

- (id)init {
    if (self=[super init]) {
        
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    //don't just reload from level
    LMGame *game = [[self.class alloc] init];
    //game
    return game;
}

- (NSString *)challenge {
    return [self.level challenge];
}

- (void)resetGame {//only lazers and mirrors have changed
    [self.level resetLevel];
    self.mirrors=nil;
    self.lazers=nil;
    self.buttons=nil;
    self.doors=nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
