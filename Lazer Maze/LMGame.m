//
//  LMGame.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMGame.h"

@implementation LMGame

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
    if (!selectedObject) {
        _selectedObject=nil;
        [self selectedObjectChanged];
    }
    if ([selectedObject isKindOfClass:[LMObject class]]&&[selectedObject conformsToProtocol:@protocol(LMSelectableObject)]) {
        _selectedObject=selectedObject;
        [self selectedObjectChanged];
    }
}

- (NSOrderedSet *)allObjects {
    if (!_allObjects) {
        _allObjects = [NSOrderedSet orderedSetWithArray:[[[self.walls array] arrayByAddingObjectsFromArray:[self.lazers array]] arrayByAddingObjectsFromArray:[self.mirrors array]]];
    }
    return _allObjects;
}

@synthesize mirrors=_mirrors, lazers=_lazers, walls=_walls, allObjects=_allObjects;

- (void)setMirrors:(NSOrderedSet *)mirrors {
    self.allObjects=nil;
    _mirrors=mirrors;
}

- (void)setLazers:(NSOrderedSet *)lazers {
    self.allObjects=nil;
    _lazers=lazers;
}

- (void)setWalls:(NSOrderedSet *)walls {
    _walls=walls;
    self.allObjects=nil;
}

- (NSOrderedSet *)mirrors {
    if (!_mirrors) {
        NSMutableArray *mirrors = [NSMutableArray array];
        void(^addMirror)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMMirror *mirror = [[LMMirror alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [mirrors addObject:mirror];
        };
        
        addMirror(1,1, OrientationDiagonalBottomToTop, ColorWhite);
        addMirror(2,0, OrientationDiagonalTopToBottom, ColorYellow);
        addMirror(3,4, OrientationDiagonalBottomToTop, ColorBlue);
        
        _mirrors=[[NSOrderedSet alloc] initWithArray:[mirrors copy]];
    }
    return _mirrors;
}

- (NSOrderedSet *)walls {
    if (!_walls) {
        NSMutableArray *walls = [NSMutableArray array];
        void(^addWall)(unsigned int, unsigned int, LMOrientation) = ^(unsigned int x, unsigned int y, LMOrientation orientation) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation];
            [walls addObject:wall];
        };
        
        addWall(0,2,OrientationRight);
        addWall(4,0,OrientationBottom);
        addWall(0,1, OrientationRight);
        addWall(1,1, OrientationTop);
        addWall(0,6, OrientationBottom);
        
        _walls=[NSOrderedSet orderedSetWithArray:[walls copy]];
    }
    return _walls;
}

- (NSOrderedSet *)lazers {
    if (!_lazers) {
        NSMutableArray *lazers = [NSMutableArray array];
        void(^addLazer)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMLazer *lazer = [[LMLazer alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [lazers addObject:lazer];
        };
        
        addLazer(0,0, OrientationRight, ColorYellow);
        addLazer(5,5, OrientationDown, ColorBlue);
        addLazer(5,0, OrientationLeft, ColorRed);
        addLazer(1,4, OrientationUp, ColorYellow);
        
        _lazers=[NSOrderedSet orderedSetWithArray:[lazers copy]];
    }
    return _lazers;
}

- (void)selectedObjectChanged {
    [[NSNotificationCenter defaultCenter] postNotificationName:LMSelectedObjectDidUpdateNotification object:self];
}

- (void)changeAngleTo:(double)angle {
    if ([self.selectedObject respondsToSelector:@selector(setAngle:)]) {
        [(LMLazer *)self.selectedObject setAngle:angle];
    }
}

- (void)objectChanged:(NSNotification *)notification {
    LMObject *object = notification.object;
    if ([object isEqual:self.selectedObject]) {
        [self selectedObjectChanged];
    }
}

- (id)init {
    if (self=[super init]) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(objectChanged:) name:LMObjectDidChangeNotification object:nil];
    }
    return self;
}

@end
