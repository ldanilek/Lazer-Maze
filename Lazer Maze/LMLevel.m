//
//  LMLevel.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMLevel.h"

#import "LMObject.h"
#import "LMWallSegment.h"
#import "LMLazer.h"
#import "LMMirror.h"
#import "LMButton.h"
#import "LMGoal.h"

@interface LMLevel ()

@property (nonatomic) int levelIndex;

@end

@implementation LMLevel

@synthesize walls=_walls, lazers=_lazers, buttons=_buttons, mirrors=_mirrors, goals=_goals;

+ (void)errorUnknownLevel:(int)invalidLevelIndex {
    [NSException raise:@"LMLevel Unknown Level Exception" format:@"%d is not a valid level index", invalidLevelIndex];
}

- (NSOrderedSet *)walls {
    if (!_walls) {
        
        NSMutableArray *walls = [NSMutableArray array];
        void(^addWall)(unsigned int, unsigned int, LMOrientation) = ^(unsigned int x, unsigned int y, LMOrientation orientation) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation];
            [walls addObject:wall];
        };
        
        switch (self.levelIndex) {
            case 1:
                addWall(0,2,OrientationRight);
                addWall(4,0,OrientationBottom);
                addWall(0,1, OrientationRight);
                addWall(1,1, OrientationTop);
                addWall(0,6, OrientationBottom);
                addWall(2,3, OrientationLeft);
                addWall(4,1, OrientationBottom);
                break;
                
            case 2:
                addWall(0,0,OrientationTop);
                addWall(0,0,OrientationLeft);
                addWall(1,0, OrientationTop);
                addWall(2, 0, OrientationTop);
                addWall(3, 0, OrientationTop);
                addWall(0,1, OrientationLeft);
                addWall(5, 6, OrientationLeft);
                break;
                
            case 3:
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        
        _walls = [NSOrderedSet orderedSetWithArray:[walls copy]];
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
        
        switch (self.levelIndex) {
            case 1:
                addLazer(1,0, OrientationLeft, ColorYellow);
                addLazer(5,5, OrientationRight, ColorBlue);
                addLazer(4,3, OrientationDown, ColorRed);
                addLazer(1,4, OrientationRight, ColorYellow);
                break;
                
            case 2:
                addLazer(4, 8, OrientationUp, ColorRed);
                addLazer(3, 7, OrientationRight, ColorYellow);
                addLazer(9, 2, OrientationLeft, ColorYellow);
                addLazer(9, 6, OrientationLeft, ColorBlue);
                break;
                
            case 3:
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        
        _lazers = [NSOrderedSet orderedSetWithArray:[lazers copy]];
    }
    return _lazers;
}

- (NSOrderedSet *)buttons {
    if (!_buttons) {
        NSMutableArray *buttons = [NSMutableArray array];
        void(^addButton)(unsigned int, unsigned int, LMOrientation, LMColor, NSSet *) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color, NSSet *linkedObjects) {
            LMButton *button = [[LMButton alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            button.linkedObjects=linkedObjects;
            [buttons addObject:button];
        };
        
        switch (self.levelIndex) {
            case 1:
                addButton(0, 2, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[0]]);
                addButton(4, 1, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[1]]);
                addButton(2, 3, OrientationLeft, ColorYellow, [NSSet setWithObject:self.lazers[3]]);
                break;
                
            case 2:
                addButton(5, 6, OrientationLeft, ColorYellow, [NSSet setWithObjects:self.lazers[1], self.lazers[2], nil]);
                addButton(3, 0, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[3]]);
                break;
                
            case 3:
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        _buttons = [NSOrderedSet orderedSetWithArray:[buttons copy]];
    }
    return _buttons;
}

- (NSOrderedSet *)goals {
    if (!_goals) {
        NSMutableArray *goals = [NSMutableArray array];
        void(^addGoal)(unsigned int, unsigned int, LMColor) = ^(unsigned int x, unsigned int y, LMColor color) {
            LMGoal *goal = [[LMGoal alloc] initWithLocationX:x y:y atOrientation:OrientationCenter withColor:color];
            [goals addObject:goal];
        };
        
        switch (self.levelIndex) {
            case 1:
                addGoal(9, 0, ColorBlue);
                break;
                
            case 2:
                addGoal(9, 9, ColorYellow);
                addGoal(5, 6, ColorRed);
                break;
                
            case 3:
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        _goals = [NSOrderedSet orderedSetWithArray:[goals copy]];
    }
    
    return _goals;
}

- (NSOrderedSet *)mirrors {
    if (!_mirrors) {
        NSMutableArray *mirrors = [NSMutableArray array];
        void(^addMirror)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMMirror *mirror = [[LMMirror alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [mirrors addObject:mirror];
        };
        
        switch (self.levelIndex) {
            case 1:
                addMirror(1,1, OrientationDiagonalTopToBottom, ColorYellow);
                addMirror(2,0, OrientationDiagonalTopToBottom, ColorYellow);
                addMirror(3,4, OrientationDiagonalBottomToTop, ColorBlue);
                addMirror(7,5, OrientationDiagonalTopToBottom, ColorBlue);
                break;
                
            case 2:
                //addMirror(2, 2, OrientationDiagonalTopToBottom, ColorRed);
                break;
                
            case 3:
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        _mirrors = [[NSOrderedSet alloc] initWithArray:[mirrors copy]];
    }
    return _mirrors;
}

- (void)resetLevel {
    _mirrors = nil;
    _lazers = nil;
    _buttons = nil;
    _goals = nil;
    _walls = nil;
}

- (id)init { //needs a level index; initialization without one makes no sense
    [NSException raise:@"LMLevel Exception" format:@"A LMLevel object cannot be initialized without a level index. Use the designated initializer initWithLevel:"];
    return nil;
}

- (id)initWithLevel:(int)levelIndex {
    if (self=[super init]) {
        self.levelIndex=levelIndex;
    }
    return self;
}

@end
