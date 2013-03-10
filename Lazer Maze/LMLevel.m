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

//constants for level indices named with the level's order created
//#define LEVEL4 8 means the fourth level created is the eight level in the game
//this is so I don't have to change all occurances of all level indices when I reorder levels
//comments after definition describe the level

#define LEVEL1 3 //first created! right angles, each lazer pushes the next button in turn.
#define LEVEL2 4 //no mirrors, start by bouncing off of goal onto button
#define LEVEL3 5 //blue and yellow point at each other in enclosed area
#define LEVEL4 1 //criss-crossing red lazers
#define LEVEL5 2 //enclosed red uses mirror to hit yellow. yellow rotates to hit goal
#define LEVEL6 6 //red can hit either blue button. one blue activates 2 yellows to doubly activate the blue, leaving red free to activate other blue
#define LEVEL7 7 //blue bounces off of goal and mirror and wall to hit yellow
#define LEVEL8 8 //very similar to level2. Some colors changed. Button must be doubly activated.
#define LEVEL9 9 //very simple, demonstrates how to hit goals and length differences
#define LEVEL10 10 //shows off colors and lengths
#define LEVEL11 11 //test mirrors

@interface LMLevel ()

@end

@implementation LMLevel

@synthesize walls=_walls, lazers=_lazers, buttons=_buttons, mirrors=_mirrors, goals=_goals;

- (NSOrderedSet *)walls {
    if (!_walls) {
        
        NSMutableArray *walls = [NSMutableArray array];
        void(^addWall)(unsigned int, unsigned int, LMOrientation) = ^(unsigned int x, unsigned int y, LMOrientation orientation) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation];
            [walls addObject:wall];
        };
        
        //adds walls all around
        void(^surroundBorder)(void) = ^(void) {
            
            //top and bottom
            for (int column = 0; column<10; column++) {
                addWall(column, 0, OrientationTop);
                addWall(column, 11, OrientationBottom);
            }
            for (int row = 0; row<12; row++) {
                addWall(0, row, OrientationLeft);
                addWall(9, row, OrientationRight);
            }
        };
        
        switch (self.levelIndex) { //starts at 1
                
            case LEVEL1:
                addWall(0,2,OrientationRight);
                addWall(4,0,OrientationBottom);
                addWall(0,1, OrientationRight);
                addWall(1,1, OrientationTop);
                addWall(0,6, OrientationBottom);
                addWall(2,3, OrientationLeft);
                addWall(4,1, OrientationBottom);
                break;
                
            case LEVEL2:
                addWall(0,0,OrientationTop);
                addWall(0,0,OrientationLeft);
                addWall(1,0, OrientationTop);
                addWall(2, 0, OrientationTop);
                addWall(3, 0, OrientationTop);
                addWall(0,1, OrientationLeft);
                addWall(5, 6, OrientationLeft);
                break;
                
            case LEVEL3:
                //walls restricting blue and yellow lazers
                addWall(1, 4, OrientationTop);
                addWall(1, 4, OrientationBottom);
                addWall(8, 4, OrientationTop);
                addWall(8, 4, OrientationBottom);
                addWall(2, 4, OrientationTop);
                addWall(2, 4, OrientationBottom);
                addWall(7, 4, OrientationTop);
                addWall(7, 4, OrientationBottom);
                addWall(3, 4, OrientationTop);
                addWall(3, 4, OrientationBottom);
                addWall(6, 4, OrientationBottom);
                addWall(6, 4, OrientationTop);
                //now for box around goals
                addWall(4, 3, OrientationTop);
                addWall(5, 3, OrientationTop);
                addWall(4, 5, OrientationBottom);
                addWall(5, 5, OrientationBottom);
                addWall(4, 3, OrientationLeft);
                addWall(5, 3, OrientationRight);
                addWall(4, 5, OrientationLeft);
                addWall(5, 5, OrientationRight);
                //wall for yellow button
                addWall(3, 8, OrientationRight);
                //wall preventing red from hitting yellow button directly
                addWall(1, 9, OrientationTop);
                addWall(2, 9, OrientationTop);
                addWall(3, 9, OrientationTop);
                //walls blocking blue button from direct hit
                addWall(0, 0, OrientationRight);
                addWall(0, 0, OrientationTop);
                break;
                
            case LEVEL4:
                addWall(6,0,OrientationLeft);
                addWall(6,4, OrientationLeft);
                break;
                
            case LEVEL5:
                addWall(0, 0, OrientationLeft);
                addWall(0, 0, OrientationTop);
                addWall(1, 0, OrientationTop);
                addWall(1, 0, OrientationBottom);
                addWall(0, 1, OrientationLeft);
                addWall(0, 1, OrientationRight);
                addWall(0, 2, OrientationLeft);
                addWall(0, 2, OrientationRight);
                addWall(2, 0, OrientationTop);
                addWall(2, 0, OrientationBottom);
                addWall(0, 2, OrientationBottom);
                addWall(2, 0, OrientationRight);
                
                break;
                
            case LEVEL6:
                //walls to enclose outside top left
                surroundBorder();
                
                addWall(0, 0, OrientationBottom);
                addWall(1, 3, OrientationBottom);
                addWall(2, 0, OrientationBottom);
                addWall(2, 3, OrientationLeft);
                addWall(2, 2, OrientationLeft);
                addWall(1, 3, OrientationLeft);
                addWall(1, 2, OrientationLeft);
                addWall(1, 4, OrientationRight);
                addWall(0, 4, OrientationBottom);
                addWall(3, 0, OrientationRight);
                addWall(2, 1, OrientationRight);
                addWall(3, 1, OrientationBottom);
                addWall(3, 1, OrientationRight);
                
                //blue hits yellow
                addWall(0, 11, OrientationTop);
                addWall(2, 11, OrientationTop);
                addWall(1, 11, OrientationTop);
                
                addWall(9, 11, OrientationTop);
                addWall(8, 11, OrientationTop);
                
                addWall(1, 5, OrientationRight);
                addWall(1, 5, OrientationBottom);
                
                break;
                
                
            case LEVEL7:
                
                surroundBorder();
                
                addWall(4, 2, OrientationTop);
                addWall(4, 2, OrientationLeft);
                addWall(4, 2, OrientationRight);
                
                addWall(5, 2, OrientationBottom);
                addWall(5, 2, OrientationRight);
                
                addWall(5, 6, OrientationRight);
                
                addWall(6, 2, OrientationTop);
                addWall(3, 2, OrientationBottom);
                
                break;
                
            case LEVEL8:
                surroundBorder();
                addWall(5, 6, OrientationLeft);
                
                break;
                
            case LEVEL9:
                addWall(2, 5, OrientationLeft);
                break;
                
            case LEVEL10:
                addWall(1, 6, OrientationTop);
                addWall(2, 4, OrientationTop);
                addWall(3, 3, OrientationTop);
                addWall(4, 2, OrientationTop);
                
                //otherside
                addWall(5, 2, OrientationTop);
                addWall(6, 3, OrientationTop);
                addWall(7, 4, OrientationTop);
                addWall(8, 6, OrientationTop);
                break;
                
            case LEVEL11:
                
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
                
            case LEVEL1:
                addLazer(1,0, OrientationLeft, ColorYellow);
                addLazer(5,5, OrientationRight, ColorBlue);
                addLazer(4,3, OrientationDown, ColorRed);
                addLazer(1,4, OrientationRight, ColorYellow);
                break;
                
            case LEVEL2:
                addLazer(4, 8, OrientationUp, ColorRed);
                addLazer(3, 7, OrientationRight, ColorYellow);
                addLazer(9, 2, OrientationLeft, ColorYellow);
                addLazer(9, 6, OrientationLeft, ColorBlue);
                break;
                
            case LEVEL3:
            {
                LMOrientation upOrDown = OrientationUp;
                if (rand()%2) {
                    upOrDown = OrientationDown;
                }
                addLazer(0, 4, upOrDown, ColorBlue); //if not moved first, blue will destroy either red or yellow mirror
                addLazer(9, 4, OrientationLeft, ColorYellow);
                addLazer(0, 9, OrientationUp, ColorRed);
                addLazer(6, 1, OrientationRight, ColorYellow);
                break;
            }
                
            case LEVEL4:
                addLazer(3, 0, OrientationLeft, ColorRed);
                addLazer(3, 4, OrientationDown, ColorRed);
                break;
                
            case LEVEL5:
                addLazer(2, 0, OrientationLeft, ColorRed);
                addLazer(5, 5, OrientationUp, ColorYellow);
                break;
                
            case LEVEL6:
                addLazer(0, 0, OrientationRight, ColorRed);
                addLazer(0, 1, OrientationDown, ColorYellow);
                addLazer(0, 5, OrientationDown, ColorBlue);
                addLazer(5, 4, OrientationUp, ColorYellow);
                addLazer(3, 10, OrientationLeft, ColorBlue);
                addLazer(5, 11, OrientationUp, ColorYellow);
                break;
                
            case LEVEL7:
                addLazer(4, 2, OrientationDown, ColorBlue);
                addLazer(6, 7, OrientationLeft, ColorRed);
                addLazer(2, 9, OrientationRight, ColorYellow);
                break;
                
            case LEVEL8:
                addLazer(4, 8, OrientationUp, ColorRed);
                addLazer(3, 7, OrientationRight, ColorYellow);
                addLazer(9, 2, OrientationLeft, ColorBlue);
                addLazer(9, 6, OrientationLeft, ColorBlue);
                break;
                
            case LEVEL9:
                addLazer(6, 2, OrientationDown, ColorRed);
                addLazer(3, 5, OrientationRight, ColorRed);
                addLazer(7, 7, OrientationUp, ColorRed);
                addLazer(2, 7, OrientationDown, ColorYellow);
                break;
                
            case LEVEL10:{
                int level = 10;
                addLazer(0, level, OrientationUp, ColorRed);
                addLazer(1, level, OrientationUp, ColorOrange);
                addLazer(2, level, OrientationUp, ColorYellow);
                addLazer(3, level, OrientationUp, ColorGreen);
                addLazer(4, level, OrientationUp, ColorBlue);
                //other way
                addLazer(9, level, OrientationUp, ColorRed);
                addLazer(8, level, OrientationUp, ColorOrange);
                addLazer(7, level, OrientationUp, ColorYellow);
                addLazer(6, level, OrientationUp, ColorGreen);
                addLazer(5, level, OrientationUp, ColorBlue);
                break;}
                
            case LEVEL11:
                addLazer(0, 0, OrientationRight, ColorRed);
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
                
            case LEVEL1:
                addButton(0, 2, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[0]]);
                addButton(4, 1, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[1]]);
                addButton(2, 3, OrientationLeft, ColorYellow, [NSSet setWithObject:self.lazers[3]]);
                break;
                
            case LEVEL2:
                addButton(5, 6, OrientationLeft, ColorYellow, [NSSet setWithObjects:self.lazers[1], self.lazers[2], nil]);
                addButton(3, 0, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[3]]);
                break;
                
            case LEVEL3:
                addButton(3, 8, OrientationRight, ColorYellow, [NSSet setWithObjects:self.lazers[1], self.lazers[3], nil]);
                addButton(0, 0, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[0]]);
                break;
                
            case LEVEL4:
                
                break;
                
            case LEVEL5:
                addButton(0, 2, OrientationBottom, ColorYellow, [NSSet setWithObject:self.lazers[1]]);
                break;
                
            case LEVEL6:
                addButton(1, 3, OrientationBottom, ColorBlue, [NSSet setWithObject:self.lazers[2]]);
                addButton(1, 4, OrientationTop, ColorYellow, [NSSet setWithObjects:self.lazers[1], self.lazers[3], nil]);
                addButton(3, 1, OrientationBottom, ColorBlue, [NSSet setWithObject:self.lazers[4]]);
                addButton(0, 11, OrientationLeft, ColorYellow, [NSSet setWithObject:self.lazers[5]]);
                break;
                
            case LEVEL7:
                addButton(9, 7, OrientationRight, ColorBlue, [NSSet setWithObjects:self.lazers[0], nil]);
                addButton(5, 2, OrientationBottom, ColorYellow, [NSSet setWithObjects:self.lazers[2], nil]);
                break;
                
            case LEVEL8:
                addButton(5, 6, OrientationLeft, ColorYellow, [NSSet setWithObjects:self.lazers[1], nil]);
                addButton(3, 0, OrientationTop, ColorBlue, [NSSet setWithObjects:self.lazers[3], self.lazers[2], nil]);
                break;
                
            case LEVEL9:
                addButton(2, 5, OrientationLeft, ColorYellow, [NSSet setWithObject:self.lazers[3]]);
                break;
                
            case LEVEL10:
                addButton(1, 6, OrientationTop, ColorOrange, [NSSet setWithObject:self.lazers[1]]);
                addButton(2, 4, OrientationTop, ColorYellow, [NSSet setWithObject:self.lazers[2]]);
                addButton(3, 3, OrientationTop, ColorGreen, [NSSet setWithObject:self.lazers[3]]);
                addButton(4, 2, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[4]]);
                //other side
                addButton(8, 6, OrientationTop, ColorOrange, [NSSet setWithObject:self.lazers[6]]);
                addButton(7, 4, OrientationTop, ColorYellow, [NSSet setWithObject:self.lazers[7]]);
                addButton(6, 3, OrientationTop, ColorGreen, [NSSet setWithObject:self.lazers[8]]);
                addButton(5, 2, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[9]]);
                break;
                
            case LEVEL11:
                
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
                
            case LEVEL1:
                addGoal(9, 0, ColorBlue);
                break;
                
            case LEVEL2:
                addGoal(9, 9, ColorYellow);
                addGoal(5, 6, ColorRed);
                break;
                
            case LEVEL3:
                addGoal(4, 5, ColorBlue);
                addGoal(5, 3, ColorYellow);
                break;
                
            case LEVEL4:
                addGoal(6, 0, ColorBlue);
                addGoal(6, 4, ColorYellow);
                break;
                
            case LEVEL5:
                addGoal(9, 0, ColorRed);
                break;
                
            case LEVEL6:
                addGoal(9, 11, ColorBlue);
                addGoal(9, 0, ColorRed);
                break;
                
                
            case LEVEL7:
                addGoal(4, 3, ColorBlue);
                break;
                
            case LEVEL8:
                addGoal(9, 9, ColorBlue);
                addGoal(5, 6, ColorRed);
                break;
                
            case LEVEL9:
                addGoal(7, 4, ColorBlue);
                addGoal(3, 8, ColorYellow);
                addGoal(9, 4, ColorRed);
                break;
                
            case LEVEL10:
                addGoal(1, 3, ColorGreen);
                addGoal(8, 3, ColorGreen);
                break;
                
            case LEVEL11:
                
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
                
            case LEVEL1:
                addMirror(1,1, OrientationDiagonalTopToBottom, ColorYellow);
                addMirror(2,0, OrientationDiagonalTopToBottom, ColorYellow);
                addMirror(3,4, OrientationDiagonalBottomToTop, ColorBlue);
                addMirror(7,5, OrientationDiagonalTopToBottom, ColorBlue);
                break;
                
            case LEVEL2:
                break;
                
            case LEVEL3:
                addMirror(0, 7, OrientationDiagonalBottomToTop, ColorWhite);
                addMirror(2, 4, OrientationDiagonalTopToBottom, ColorRed);
                addMirror(5, 4, OrientationDiagonalBottomToTop, ColorYellow);
                break;
                
            case LEVEL4:
                
                break;
                
            case LEVEL5:
                addMirror(8, 0, OrientationDiagonalBottomToTop, ColorRed);
                break;
                
            case LEVEL6:
                addMirror(3, 0, OrientationDiagonalTopToBottom, ColorRed);
                addMirror(5, 3, OrientationDiagonalTopToBottom, ColorBlue);
                //addMirror(3, 11, OrientationDiagonalTopToBottom, ColorBlue);
                break;
                
            case LEVEL7:
                
                addMirror(5, 2, OrientationDiagonalBottomToTop, ColorBlue);
                break;
                
            case LEVEL8:
                
                break;
                
            case LEVEL9:
                break;
                
            case LEVEL10:
                break;
                
            case LEVEL11:
                addMirror(3, 0, OrientationDiagonalTopToBottom, ColorWhite);
                break;
                
            default:
                [self.class errorUnknownLevel:self.levelIndex];
                break;
        }
        _mirrors = [[NSOrderedSet alloc] initWithArray:[mirrors copy]];
    }
    return _mirrors;
}



- (NSString *)challenge {
    NSString *challenge;
    
    switch (self.levelIndex) {
        
            
        case LEVEL6:
            challenge = CHALLENGE_DONT_USE_MIRRORS;
            break;
    }
    if (!challenge) {
        challenge = CHALLENGE_NONE;
    }
    
    return challenge;
}


+ (void)errorUnknownLevel:(int)invalidLevelIndex {
    [NSException raise:@"LMLevel Unknown Level Exception" format:@"%d is not a valid level index", invalidLevelIndex];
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
