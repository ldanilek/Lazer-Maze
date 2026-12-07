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
#import "LMDoor.h"

//constants for level indices named with the level's order created
//this is so I don't have to change all occurances of all level indices when I reorder levels
//in order that they are numbered, thanks to enum's auto-numbering

enum LEVELS {
    NO_LEVEL = 0,//go up from 0
    LEVEL16,//simple lazer
    LEVEL4, //criss-crossing red lazers
    LEVEL19, //needs precision
    LEVEL15, //teach button
    LEVEL12, //teach reflecting colors
    LEVEL9, //very simple, demonstrates how to hit goals and length differences
    LEVEL10, //shows off colors and lengths in symetrical pattern
    LEVEL14, //simple level - mirror must be used to hit goal (teaches mirror)
    LEVEL5, //enclosed red uses mirror to hit yellow. yellow rotates to hit goal. first white mirror
    LEVEL11=28, //choose from many choices of buttons. Maze-like.
    LEVEL13=11, //shooting gallery - blue lazer and lots of useless yellow/red mirrors
    LEVEL1, //first created! right angles, each lazer pushes the next button in turn.
    LEVEL3, //blue and yellow point at each other in enclosed area
    LEVEL2, //no mirrors, start by bouncing off of goal onto button
    LEVEL8, //very similar to level 2. Some colors changed. Button must be doubly activated.
    LEVEL7, //blue bounces off of goal and mirror and wall to hit yellow
    LEVEL6, //red can hit either blue button. one blue activates 2 yellows to doubly activate the blue, leaving red free to activate other blue
    LEVEL17, //back again palin
    LEVEL18, //
};


//Levels can be plist named Level%d;%d.plist, actual displayed level and type

@interface LMLevel ()

@property (strong, nonatomic) NSDictionary *levelFile;

@end

@implementation LMLevel

- (NSDictionary *)levelFile {
    if (!_levelFile) {
        NSString *levelName = [NSString stringWithFormat:@"Level%d;%d.plist", self.levelIndex, self.levelType];
        NSString *path = [[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:levelName];
        _levelFile = [NSDictionary dictionaryWithContentsOfFile:path];
    }
    return _levelFile;
}

- (NSString *)name {
    NSString *name;
    if (self.levelType==LMLevelFoggy) {
        switch (self.levelIndex) {
            case LEVEL1:
                name = @"Roundabaout";
                break;
                
            case LEVEL2:
                name = @"Bouncy Circle";
                break;
                
            case LEVEL3:
                name = @"Face off";
                break;
                
            case LEVEL4:
                name = @"Criss-Cross";
                break;
                
            case LEVEL5:
                name = @"Indirect";
                break;
                
            case LEVEL6:
                name = @"Two Possibilities";
                break;
                
            case LEVEL7:
                name = @"Rebound";
                break;
                
            case LEVEL8:
                name = @"Same, Same";
                break;
            
            case LEVEL9:
                name = @"One-way";
                break;
                
            case LEVEL10:
                name = @"Suspension";
                break;
                
            case LEVEL11:
                name = @"More than a minute to solve";
                break;
                
            case LEVEL12:
                name = @"Reflections";
                break;
                
            case LEVEL13:
                name = @"Overload";
                break;
                
            case LEVEL14:
                name = @"Mirror, Mirror";
                break;
                
            case LEVEL15:
                name = @"Depressing";
                break;
                
            default: {
                name= [self levelFile][@"Name"];
            }
                
        }
    } else {
        name= [self levelFile][@"Name"];
    }
    
    return name;
}


@synthesize walls=_walls, lazers=_lazers, buttons=_buttons, mirrors=_mirrors, goals=_goals, doors=_doors;

- (NSOrderedSet *)walls {
    if (!_walls) {
        
        NSMutableArray *walls = [NSMutableArray array];
        void(^addWall)(unsigned int, unsigned int, LMOrientation) = ^(unsigned int x, unsigned int y, LMOrientation orientation) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation];
            [walls addObject:wall];
        };
        void(^addColoredWall)(unsigned int, unsigned int, LMOrientation, LMColor, LMWallType) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color, LMWallType wallType) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            wall.wallType=wallType;
            [walls addObject:wall];
        };
        void(^addEncodedWall)(NSString *encodedWall) = ^(NSString *encodedWall) {
            NSArray *parts = [encodedWall componentsSeparatedByString:@","];
            if (parts.count==3) {//white wall by default
                addWall([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]));
            } else {
                LMWallType wallType=LMWall;
                if (parts.count==5) {
                    wallType=LMWallTypeMakeFromString(parts[4]);
                }
                addColoredWall([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]), LMColorMakeFromString(parts[3]), wallType);
            }
            
            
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
        
        if (self.levelType==LMLevelFoggy) {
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
                    surroundBorder();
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
                    
                    //other side
                    addWall(5, 2, OrientationTop);
                    addWall(6, 3, OrientationTop);
                    addWall(7, 4, OrientationTop);
                    addWall(8, 6, OrientationTop);
                    
                    //prevent yellow
                    addWall(1, 5, OrientationRight);
                    addWall(8, 5, OrientationLeft);
                    break;
                    
                case LEVEL11:
                    surroundBorder();
                    addWall(9, 11, OrientationTop);
                    addWall(8, 11, OrientationTop);
                    addWall(7, 11, OrientationTop);
                    addWall(5, 11, OrientationLeft);
                    
                    addWall(5, 10, OrientationLeft);
                    addWall(5, 10, OrientationTop);
                    addWall(5, 10, OrientationRight);
                    
                    addWall(6, 10, OrientationLeft);
                    addWall(6, 10, OrientationTop);
                    addWall(6, 10, OrientationRight);
                    
                    addWall(8, 10, OrientationTop);
                    addWall(8, 9, OrientationRight);
                    addWall(8, 9, OrientationTop);
                    
                    addWall(7, 9, OrientationTop);
                    addWall(6, 9, OrientationTop);
                    addWall(5, 9, OrientationTop);
                    
                    addWall(9, 8, OrientationTop);
                    addWall(8, 8, OrientationTop);
                    addWall(7, 8, OrientationTop);
                    addWall(6, 8, OrientationTop);
                    
                    addWall(4, 9, OrientationTop);
                    addWall(3, 10, OrientationRight);
                    addWall(3, 11, OrientationRight);
                    addWall(3, 10, OrientationLeft);
                    addWall(3, 11, OrientationLeft);
                    
                    addWall(3, 9, OrientationTop);
                    addWall(3, 9, OrientationLeft);
                    
                    //spiral
                    addWall(2, 9, OrientationTop);
                    addWall(1, 9, OrientationTop);
                    addWall(1, 9, OrientationLeft);
                    addWall(1, 10, OrientationLeft);
                    addWall(1, 10, OrientationDown);
                    addWall(1, 10, OrientationRight);
                    
                    addWall(0, 8, OrientationTop);
                    addWall(1, 8, OrientationTop);
                    addWall(2, 8, OrientationTop);
                    addWall(3, 8, OrientationTop);
                    addWall(4, 8, OrientationTop);
                    addWall(5, 8, OrientationTop);
                    addWall(5, 8, OrientationRight);
                    
                    addWall(4, 7, OrientationTop);
                    addWall(5, 7, OrientationTop);
                    addWall(6, 7, OrientationTop);
                    addWall(7, 7, OrientationTop);
                    addWall(8, 7, OrientationTop);
                    addWall(3, 7, OrientationTop);
                    addWall(1, 7, OrientationTop);
                    addWall(2, 7, OrientationRight);
                    addWall(1, 7, OrientationRight);
                    
                    addWall(4, 6, OrientationTop);
                    addWall(5, 6, OrientationTop);
                    addWall(6, 6, OrientationTop);
                    addWall(7, 6, OrientationTop);
                    addWall(8, 6, OrientationTop);
                    addWall(3, 6, OrientationTop);
                    addWall(2, 6, OrientationTop) ;
                    addWall(1, 6, OrientationTop);
                    addWall(0, 6, OrientationTop);
                    addWall(9, 6, OrientationTop);
                    
                    //enclose yellow
                    addWall(0, 5, OrientationRight);
                    addWall(0, 4, OrientationRight);
                    addWall(0, 3, OrientationRight);
                    addWall(0, 2, OrientationRight);
                    addWall(0, 1, OrientationRight);
                    addWall(1, 0, OrientationBottom);
                    addWall(2, 0, OrientationBottom);
                    addWall(2, 0, OrientationRight);
                    
                    //enclose green
                    addWall(2, 1, OrientationBottom);
                    addWall(3, 1, OrientationBottom);
                    addWall(3, 1, OrientationRight);
                    addWall(4, 0, OrientationBottom);
                    
                    addWall(1, 2, OrientationRight);
                    addWall(1, 3, OrientationRight);
                    addWall(1, 4, OrientationRight);
                    
                    addWall(2, 3, OrientationRight);
                    addWall(2, 4, OrientationRight);
                    addWall(2, 5, OrientationRight);
                    addWall(2, 2, OrientationRight);
                    
                    addWall(5, 0, OrientationBottom);
                    addWall(6, 0, OrientationBottom);
                    addWall(7, 0, OrientationBottom);
                    addWall(8, 0, OrientationBottom);
                    addWall(8, 0, OrientationRight);
                    
                    //yellow
                    addWall(9, 1, OrientationBottom);
                    addWall(8, 1, OrientationBottom);
                    addWall(7, 1, OrientationBottom);
                    addWall(6, 1, OrientationBottom);
                    addWall(5, 1, OrientationBottom);
                    addWall(4, 2, OrientationRight);
                    addWall(4, 2, OrientationBottom);
                    addWall(4, 2, OrientationLeft);
                    
                    //blue
                    addWall(9, 4, OrientationLeft);
                    addWall(9, 3, OrientationLeft);
                    addWall(8, 2, OrientationBottom);
                    addWall(7, 2, OrientationBottom);
                    addWall(6, 2, OrientationBottom);
                    addWall(5, 2, OrientationBottom);
                    addWall(8, 5, OrientationTop);
                    
                    addWall(7, 5, OrientationLeft);
                    addWall(7, 4, OrientationLeft);
                    addWall(7, 4, OrientationTop);
                    addWall(8, 4, OrientationTop);
                    
                    //orange
                    addWall(3, 3, OrientationRight);
                    addWall(3, 4, OrientationRight);
                    addWall(4, 4, OrientationBottom);
                    addWall(5, 4, OrientationBottom);
                    addWall(6, 4, OrientationBottom);
                    
                    //yellow
                    addWall(5, 4, OrientationTop);
                    addWall(6, 4, OrientationTop);
                    
                    break;
                    
                case LEVEL12:
                    addWall(9, 4, OrientationRight);
                    break;
                    
                case LEVEL13:
                    surroundBorder();
                    addWall(0, 5, OrientationTop);
                    break;
                    
                case LEVEL14:
                    addWall(5, 8, OrientationLeft);
                    break;
                    
                case LEVEL15:
                    addWall(3, 7, OrientationRight);
                    break;
                    
                default:
                {
                    NSDictionary *levelText = [self levelFile];
                    NSArray *encodedWalls = levelText[@"Walls"];
                    if ([levelText[@"Surround"] boolValue]) {
                        surroundBorder();
                    }
                    for (NSString *encodedWall in encodedWalls) {
                        addEncodedWall(encodedWall);
                    }
                    break;
                }
            }
            
        } else {
            NSDictionary *levelText = [self levelFile];
            NSArray *encodedWalls = levelText[@"Walls"];
            if ([levelText[@"Surround"] boolValue]) {
                surroundBorder();
            }
            for (NSString *encodedWall in encodedWalls) {
                addEncodedWall(encodedWall);
            }
        }
        
        
        _walls = [NSOrderedSet orderedSetWithArray:[walls copy]];
    }
    return _walls;
}

- (NSOrderedSet *)doors {
    if (!_doors) {
        NSMutableArray *doors = [NSMutableArray array];
        void(^addDoor)(unsigned int, unsigned int, LMOrientation, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMOrientation open, LMColor color) {
            LMDoor *door = [[LMDoor alloc] initWithLocationX:x y:y atOrientation:orientation openOrientation:open withColor:color];
            [doors addObject:door];
        };
        void(^addEncodedDoor)(NSString *) = ^(NSString *encodedDoor) {
            NSArray *parts = [encodedDoor componentsSeparatedByString:@","];
            
            addDoor([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]), LMOrientationMakeFromString(parts[3]), LMColorMakeFromString(parts[4]));
        };
        
        NSDictionary *level = [self levelFile];
        NSArray *doorsCode = level[@"Doors"];
        for (NSString *door in doorsCode) {
            addEncodedDoor(door);
        }
        
        _doors=[NSOrderedSet orderedSetWithArray:doors];
    }
    return _doors;
}

- (NSOrderedSet *)lazers {
    if (!_lazers) {
        
        NSMutableArray *lazers = [NSMutableArray array];
        void(^addLazer)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMLazer *lazer = [[LMLazer alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [lazers addObject:lazer];
        };
        void(^addEncodedLazer)(NSString *) = ^(NSString *encodedLazer) {
            NSArray *parts = [encodedLazer componentsSeparatedByString:@","];
            
            addLazer([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]), LMColorMakeFromString(parts[3]));
        };
        
        if (self.levelType==LMLevelFoggy) {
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
                    addLazer(7, 2, OrientationDown, ColorRed);
                    addLazer(3, 5, OrientationDown, ColorRed);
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
                    addLazer(9, 11, OrientationLeft, ColorRed);
                    addLazer(7, 10, OrientationRight, ColorYellow);
                    addLazer(8, 7, OrientationLeft, ColorBlue);
                    addLazer(2, 11, OrientationUp, ColorBlue);
                    addLazer(0, 5, OrientationUp, ColorYellow);
                    
                    addLazer(1, 1, OrientationDown, ColorGreen);
                    addLazer(9, 0, OrientationDown, ColorYellow);
                    addLazer(3, 2, OrientationDown, ColorOrange);
                    
                    addLazer(8, 5, OrientationLeft, ColorBlue);
                    
                    addLazer(8, 3, OrientationLeft, ColorYellow);
                    break;
                    
                case LEVEL12:
                    addLazer(7, 4, OrientationTop, ColorRed);
                    addLazer(7, 10, OrientationLeft, ColorBlue);
                    break;
                    
                case LEVEL13:
                    addLazer(0, 3, OrientationRight, ColorRed);
                    addLazer(5, 6, OrientationBottom, ColorBlue);
                    break;
                    
                case LEVEL14:
                    addLazer(4, 8, OrientationTop, ColorRed);
                    break;
                    
                case LEVEL15:
                    addLazer(1, 5, OrientationDown, ColorRed);
                    addLazer(5, 4, OrientationRight, ColorGreen);
                    break;
                    
                default:
                {
                    NSDictionary *levelText = [self levelFile];
                    NSArray *encodedLazers = levelText[@"Lazers"];
                    for (NSString *encodedLazer in encodedLazers) {
                        addEncodedLazer(encodedLazer);
                    }
                    break;
                }
            }
        } else {
            NSDictionary *levelText = [self levelFile];
            NSArray *encodedLazers = levelText[@"Lazers"];
            for (NSString *encodedLazer in encodedLazers) {
                addEncodedLazer(encodedLazer);
            }
        }
        
        
        
        _lazers = [NSOrderedSet orderedSetWithArray:[lazers copy]];
    }
    return _lazers;
}

- (id)linkedObjectForString:(NSString *)encodedLink {
    NSOrderedSet *set = self.lazers;
    if ([encodedLink hasPrefix:@"d"]) {//door
        set=self.doors;
        encodedLink=[encodedLink substringFromIndex:1];
    }
    return set[[encodedLink intValue]];
}

- (NSOrderedSet *)buttons {
    if (!_buttons) {
        NSMutableArray *buttons = [NSMutableArray array];
        void(^addButton)(unsigned int, unsigned int, LMOrientation, LMColor, NSSet *) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color, NSSet *linkedObjects) {
            LMButton *button = [[LMButton alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            button.linkedObjects=linkedObjects;
            [buttons addObject:button];
        };
        void(^addEncodedButton)(NSString *) = ^(NSString *encodedButton) {
            NSArray *parts = [encodedButton componentsSeparatedByString:@","];
            NSSet *links = nil;
            if (parts.count>=5) {//links
                NSMutableSet *linksm = [NSMutableSet set];
                for (int partsIndex=4; partsIndex<parts.count; partsIndex++) {
                    [linksm addObject:[self linkedObjectForString:parts[partsIndex]]];
                }
                links = [linksm copy];
            }
            addButton([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]), LMColorMakeFromString(parts[3]), links);
        };
        
        if (self.levelType==LMLevelFoggy) {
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
                    addButton(6, 10, OrientationTop, ColorYellow, [NSSet setWithObject:self.lazers[1]]);
                    addButton(5, 10, OrientationRight, ColorBlue, [NSSet setWithObject:self.lazers[3]]);
                    
                    addButton(9, 9, OrientationRight, ColorRed, nil);
                    addButton(9, 9, OrientationLeft, ColorRed, nil);
                    addButton(6, 8, OrientationLeft, ColorBlue, [NSSet setWithObject:self.lazers[2]]);
                    
                    addButton(3, 11, OrientationBottom, ColorBlue, [NSSet setWithObject:self.lazers[3]]);
                    addButton(4, 11, OrientationBottom, ColorBlue, [NSSet setWithObject:self.lazers[2]]);
                    
                    addButton(6, 9, OrientationTop, ColorRed, nil);
                    addButton(6, 9, OrientationBottom, ColorRed, nil);
                    addButton(5, 9, OrientationTop, ColorRed, nil);
                    addButton(5, 9, OrientationBottom, ColorRed, nil);
                    
                    //spirals
                    addButton(2, 10, OrientationRight, ColorRed, nil);
                    addButton(2, 10, OrientationLeft, ColorRed, nil);
                    addButton(1, 10, OrientationLeft, ColorRed, nil);
                    addButton(1, 10, OrientationBottom, ColorRed, nil);
                    addButton(2, 9, OrientationRight, ColorRed, nil);
                    addButton(2, 9, OrientationTop, ColorRed, nil);
                    addButton(1, 9, OrientationLeft, ColorRed, nil);
                    addButton(1, 9, OrientationTop, ColorRed, nil);
                    
                    addButton(1, 10, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[4]]);
                    addButton(5, 8, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[4]]);
                    
                    addButton(2, 7, OrientationLeft, ColorYellow, [NSSet setWithObject:self.lazers[4]]);
                    addButton(1, 7, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[4]]);
                    
                    addButton(2, 0, OrientationRight, ColorGreen, [NSSet setWithObject:self.lazers[5]]);
                    
                    addButton(2, 2, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[6]]);
                    addButton(8, 0, OrientationRight, ColorBlue, [NSSet setWithObject:self.lazers[8]]);
                    
                    addButton(4, 2, OrientationBottom, ColorOrange, [NSSet setWithObject:self.lazers[7]]);
                    addButton(5, 2, OrientationLeft, ColorOrange, [NSSet setWithObject:self.lazers[7]]);
                    addButton(8, 4, OrientationBottom, ColorOrange, [NSSet setWithObject:self.lazers[7]]);
                    
                    addButton(6, 5, OrientationRight, ColorYellow, [NSSet setWithObject:self.lazers[9]]);
                    break;
                    
                case LEVEL12:
                    addButton(9, 4, OrientationRight, ColorBlue, [NSSet setWithObject:self.lazers[1]]);
                    break;
                    
                case LEVEL13:
                    addButton(0, 5, OrientationTop, ColorBlue, [NSSet setWithObject:self.lazers[1]]);
                    break;
                    
                case LEVEL14:
                    break;
                    
                case LEVEL15:
                    addButton(3, 7, OrientationRight, ColorGreen, [NSSet setWithObject:self.lazers[1]]);
                    break;
                    
                default:
                {
                    NSDictionary *levelText = [self levelFile];
                    NSArray *encodedButtons = levelText[@"Buttons"];
                    for (NSString *encodedButton in encodedButtons) {
                        addEncodedButton(encodedButton);
                    }
                    break;
                }
                    
            }
        } else {
            NSDictionary *levelText = [self levelFile];
            NSArray *encodedButtons = levelText[@"Buttons"];
            for (NSString *encodedButton in encodedButtons) {
                addEncodedButton(encodedButton);
            }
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
        void(^addEncodedGoal)(NSString *) = ^(NSString *encodedGoal) {
            NSArray *parts = [encodedGoal componentsSeparatedByString:@","];
            
            addGoal([parts[0] intValue], [parts[1] intValue], LMColorMakeFromString(parts[2]));
        };
        
        if (self.levelType==LMLevelFoggy) {
            switch (self.levelIndex) {
                    
                case LEVEL1:
                    addGoal(9, 0, ColorBlue);
                    break;
                    
                case LEVEL2:
                    addGoal(9, 9, ColorYellow);
                    addGoal(5, 6, ColorRed);
                    break;
                    
                case LEVEL3:
                    addGoal(5, 5, ColorBlue);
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
                    addGoal(6, 4, ColorGreen);
                    break;
                    
                case LEVEL12:
                    addGoal(7, 6, ColorRed);
                    break;
                    
                case LEVEL13:
                    addGoal(0, 0, ColorRed);
                    break;
                    
                case LEVEL14:
                    addGoal(5, 8, ColorOrange);
                    break;
                    
                case LEVEL15:
                    addGoal(8, 10, ColorBlue);
                    break;
                    
                default:
                {
                    NSDictionary *levelText = [self levelFile];
                    NSArray *encodedGoals = levelText[@"Goals"];
                    for (NSString *encodedGoal in encodedGoals) {
                        addEncodedGoal(encodedGoal);
                    }
                    break;
                }
            }
        } else {
            NSDictionary *levelText = [self levelFile];
            NSArray *encodedGoals = levelText[@"Goals"];
            for (NSString *encodedGoal in encodedGoals) {
                addEncodedGoal(encodedGoal);
            }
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
        void(^addEncodedMirror)(NSString *) = ^(NSString *encodedMirror) {
            NSArray *parts = [encodedMirror componentsSeparatedByString:@","];
            
            addMirror([parts[0] intValue], [parts[1] intValue], LMOrientationMakeFromString(parts[2]), LMColorMakeFromString(parts[3]));
        };
        
        if (self.levelType==LMLevelFoggy) {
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
                    addMirror(5, 4, OrientationDiagonalTopToBottom, ColorRed);
                    addMirror(2, 4, OrientationDiagonalBottomToTop, ColorYellow);
                    break;
                    
                case LEVEL4:
                    
                    break;
                    
                case LEVEL5:
                    addMirror(8, 0, OrientationDiagonalBottomToTop, ColorWhite);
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
                    addMirror(4, 9, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(9, 2, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(3, 7, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(4, 7, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(2, 9, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(2, 5, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(8, 4, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(0, 11, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(0, 6, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(2, 2, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(9, 10, OrientationDiagonalBottomToTop, ColorWhite);
                    addMirror(3, 3, OrientationDiagonalBottomToTop, ColorWhite);
                    break;
                    
                case LEVEL12:
                    
                    break;
                    
                case LEVEL13://a shooting gallery, needs lots of fish
                    for (int column=1; column<=9; column++) {
                        for (int row = 0; row<=11; row++) {
                            if (!(row==6 && column==5)) {
                                LMOrientation upOrDown = OrientationDiagonalBottomToTop;
                                if (rand()%2) {
                                    upOrDown = OrientationDiagonalTopToBottom;
                                }
                                LMColor color = ColorYellow;
                                if (rand()%2) {
                                    color = ColorRed;
                                }
                                addMirror(column, row, upOrDown, color);
                            }
                        }
                    }
                    break;
                    
                case LEVEL14:
                    addMirror(3, 7, OrientationDiagonalTopToBottom, ColorRed);
                    break;
                    
                case LEVEL15:
                    break;
                    
                default:
                {
                    NSDictionary *levelText = [self levelFile];
                    NSArray *encodedMirrors = levelText[@"Mirrors"];
                    for (NSString *encodedMirror in encodedMirrors) {
                        addEncodedMirror(encodedMirror);
                    }
                    break;
                }
            }
        } else {
            NSDictionary *levelText = [self levelFile];
            NSArray *encodedMirrors = levelText[@"Mirrors"];
            for (NSString *encodedMirror in encodedMirrors) {
                addEncodedMirror(encodedMirror);
            }
        }
        
        _mirrors = [[NSOrderedSet alloc] initWithArray:[mirrors copy]];
    }
    return _mirrors;
}



- (NSString *)challenge {
    NSString *challenge;
    if (self.levelType==LMLevelFoggy) {
        switch (self.levelIndex) {
            case LEVEL1:
                challenge=CHALLENGE_RIGHT_ANGLES;
                break;
            
            case LEVEL2:
                challenge=CHALLENGE_FINISH_TOGETHER;
                break;
            case LEVEL3:
                challenge = CHALLENGE_FINISH_TOGETHER;//CHALLENGE_RIGHT_ANGLES;//also possible
                break;
                
            case LEVEL6:
                challenge = CHALLENGE_DONT_USE_MIRRORS;
                break;
                
            case LEVEL11:
                challenge=CHALLENGE_RIGHT_ANGLES;
                break;
                
            case LEVEL14:
                challenge=CHALLENGE_DONT_ROTATE_MIRRORS;
                break;
                
            case LEVEL9:
                challenge = CHALLENGE_DONT_CROSS_BEAMS;
                break;
            
            case 22://bluegreen
            challenge=CHALLENGE_RIGHT_ANGLES;
            break;
            
            default:{
                challenge = [self levelFile][@"Challenge"];
            }
        }
    } else {
        challenge = [self levelFile][@"Challenge"];
    }
    
    if (!challenge) {
        challenge = CHALLENGE_NONE;
    }
    
    return challenge;
}

- (NSString *)instruction {
    NSString *instruction;
    
    if (self.levelType==LMLevelFoggy) {
        switch (self.levelIndex) {
            case LEVEL12:
                instruction = @"Law of Optics:\nRed objects reflect red beams.\nOnly absorbed beams will push buttons or activate goals.";
                break;
                
            case LEVEL4:
                instruction = @"Two lazers for two goals, but walls get in the way";
                break;
                
            case LEVEL14:
                instruction = @"Mirrors reflect lazer beams.\nDrag on mirrors to move them.\nDrag elsewhere to rotate.\n";
                break;
                
            case LEVEL5:
                instruction = @"White mirrors reflect beams of all colors.";
                break;
                
            case LEVEL15:
                instruction = @"Use the green button to turn on the green lazer.";
                break;
                
            case LEVEL13:
                instruction = @"Lazer beams overload mirrors of higher wavelength.";
                break;
                
            default: {
                instruction = [self levelFile][@"Instruction"];
            }
        }

    } else {
        instruction = [self levelFile][@"Instruction"];
    }
    return instruction;
}

- (CGRect)rectForInstruction {
    CGRect rect;
    BOOL ipad = UIDevice.currentDevice.userInterfaceIdiom==UIUserInterfaceIdiomPad;
    
    
    if (self.levelType==LMLevelFoggy) {
        switch (self.levelIndex) {
            case LEVEL12:
                rect = CGRectMake(ipad ? 80 : 10, ipad?180:10, 200, 200);
                break;
                
            case LEVEL4:
                rect = CGRectMake(ipad ? 300:10, ipad ? 500:200, 300, 70);
                break;
                
            case LEVEL14:
                rect = CGRectMake(ipad?200:10, ipad?100:10, 300, 100);
                break;
                
            case LEVEL5:
                rect = CGRectMake(ipad?300:10, ipad?600:230, 300, 60);
                break;
                
            case LEVEL15:
                rect = CGRectMake(ipad?200:10, 10, 300, 80);
                break;
                
            case LEVEL13:
                rect = CGRectMake(10, ipad?600:230, 150, 140);
                break;
                
            default:
            {
                NSDictionary *level = [self levelFile];
                NSString *rectString = ipad?level[@"Instruction Rect iPad"]:level[@"Instruction Rect"];
                rect = CGRectFromString(rectString);
            }
        }
    } else {
        NSDictionary *level = [self levelFile];
        NSString *rectString = ipad?level[@"Instruction Rect iPad"]:level[@"Instruction Rect"];
        rect = CGRectFromString(rectString);
    }
    
    return rect;
}


+ (void)errorUnknownLevel:(int)invalidLevelIndex {
    [NSException raise:@"LMLevel Unknown Level Exception" format:@"%d is not a valid level index", invalidLevelIndex];
}

- (void)setLevelIndex:(int)levelIndex {
    _levelIndex=levelIndex;
}

- (void)resetLevel {
    _mirrors = nil;
    _lazers = nil;
    _buttons = nil;
    _goals = nil;
    _walls = nil;
    _doors = nil;
}

- (id)init { //needs a level index; initialization without one makes no sense
    [NSException raise:@"LMLevel Exception" format:@"A LMLevel object cannot be initialized without a level index. Use the designated initializer initWithLevel:"];
    return nil;
}

- (id)initWithLevel:(int)levelIndex type:(LMLevelType)type {
    if (self=[super init]) {
        self.levelType=type;
        self.levelIndex=levelIndex;
    }
    return self;
}

+ (int)numberOfLevelsCompletedWithType:(LMLevelType)type {
    int max = MAX_LEVEL;
    if (type==LMLevelClear) {
        max=MAX_CLEAR_LEVEL;
    }
    int count = 0;
    for (int i=1; i<=max; i++) {
        if ([self completedLevel:i type:type]) {
            count++;
        }
    }
    return count;
}

+ (NSString *)completionKeyForLevel:(int)level type:(LMLevelType)type {
    return [NSString stringWithFormat:@"completed level %d type %d",level, type];
}
+ (NSString *)challengeKeyForLevel:(int)level type:(LMLevelType)type {
    return [NSString stringWithFormat:@"completed challenge for level %d type %d",level, type];
}

+ (BOOL)completedLevel:(int)level type:(LMLevelType)type {
    if (level<=0) {
        return YES;
    }
    NSString *key = [self completionKeyForLevel:level type:type];
    
    return [[NSUserDefaults standardUserDefaults] boolForKey:key] || [[NSUbiquitousKeyValueStore defaultStore] boolForKey:key];
}

+ (BOOL)completedChallengeForLevel:(int)level type:(LMLevelType)type {
    NSString *key =[self challengeKeyForLevel:level type:type];
    return [[NSUserDefaults standardUserDefaults] boolForKey:key]||[[NSUbiquitousKeyValueStore defaultStore] boolForKey:key];
}

+ (void)completeLevel:(int)level type:(LMLevelType)type challenge:(BOOL)challenge {
    NSString *key = [self completionKeyForLevel:level type:type];
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:key];
    [[NSUbiquitousKeyValueStore defaultStore] setBool:YES forKey:key];
    if (![self completedChallengeForLevel:level type:type]) {
        NSString *challengeKey = [self challengeKeyForLevel:level type:type];
        [[NSUserDefaults standardUserDefaults] setBool:challenge forKey:challengeKey];
        [[NSUbiquitousKeyValueStore defaultStore] setBool:challenge forKey:challengeKey];
    }
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (BOOL)resetAllLevels {
    for (int level = 1; level<=MAX_LEVEL; level++) {
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self completionKeyForLevel:level type:LMLevelFoggy]];
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self challengeKeyForLevel:level type:LMLevelFoggy]];
        [[NSUbiquitousKeyValueStore defaultStore] setBool:NO forKey:[self completionKeyForLevel:level type:LMLevelFoggy]];
        [[NSUbiquitousKeyValueStore defaultStore] setBool:NO forKey:[self challengeKeyForLevel:level type:LMLevelFoggy]];
    }
    for (int level=1; level<=MAX_CLEAR_LEVEL; level++) {
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self completionKeyForLevel:level type:LMLevelClear]];
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self challengeKeyForLevel:level type:LMLevelClear]];
        [[NSUbiquitousKeyValueStore defaultStore] setBool:NO forKey:[self completionKeyForLevel:level type:LMLevelClear]];
        [[NSUbiquitousKeyValueStore defaultStore] setBool:NO forKey:[self challengeKeyForLevel:level type:LMLevelClear]];
    }
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

//the user will probably never activate this. therefore, don't need to do iCloud sync.
+ (BOOL)unlockAllLevels {
    for (int level = 1; level<=MAX_LEVEL; level++) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:[self completionKeyForLevel:level type:LMLevelFoggy]];
    }
    for (int level=1; level<=MAX_CLEAR_LEVEL; level++) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:[self completionKeyForLevel:level type:LMLevelClear]];
    }
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)downloadFromICloud {
    for (int level = 1; level<=MAX_LEVEL; level++) {
        NSString *key = [self completionKeyForLevel:level type:LMLevelFoggy];
        [[NSUserDefaults standardUserDefaults] setBool:[[NSUbiquitousKeyValueStore defaultStore] boolForKey:key] forKey:key];
    }
    for (int level=1; level<=MAX_CLEAR_LEVEL; level++) {
        NSString *key = [self completionKeyForLevel:level type:LMLevelClear];
        [[NSUserDefaults standardUserDefaults] setBool:[[NSUbiquitousKeyValueStore defaultStore] boolForKey:key] forKey:key];
    }
}

@end
