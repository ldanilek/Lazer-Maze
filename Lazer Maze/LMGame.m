//
//  LMGame.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMGame.h"

@implementation LMGame

- (NSSet *)allObjects {
    return [[self.walls setByAddingObjectsFromSet:self.lazers] setByAddingObjectsFromSet:self.mirrors];
}

- (NSSet *)mirrors {
    if (!_mirrors) {
        NSMutableArray *mirrors = [NSMutableArray array];
        void(^addMirror)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMMirror *mirror = [[LMMirror alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [mirrors addObject:mirror];
        };
        
        addMirror(1,1, OrientationDiagonalBottomToTop, ColorYellow);
        
        _mirrors=[NSSet setWithArray:[mirrors copy]];
    }
    return _mirrors;
}

- (NSSet *)walls {
    if (!_walls) {
        NSMutableArray *walls = [NSMutableArray array];
        void(^addWall)(unsigned int, unsigned int, LMOrientation) = ^(unsigned int x, unsigned int y, LMOrientation orientation) {
            LMWallSegment *wall = [[LMWallSegment alloc] initWithLocationX:x y:y atOrientation:orientation];
            [walls addObject:wall];
        };
        
        addWall(0,0,OrientationBottom);
        addWall(0,0,OrientationRight);
        addWall(0,1, OrientationRight);
        addWall(1,1, OrientationTop);
        addWall(0,6, OrientationBottom);
        
        _walls=[NSSet setWithArray:[walls copy]];
    }
    return _walls;
}

- (NSSet *)lazers {
    if (!_lazers) {
        NSMutableArray *lazers = [NSMutableArray array];
        void(^addLazer)(unsigned int, unsigned int, LMOrientation, LMColor) = ^(unsigned int x, unsigned int y, LMOrientation orientation, LMColor color) {
            LMLazer *lazer = [[LMLazer alloc] initWithLocationX:x y:y atOrientation:orientation withColor:color];
            [lazers addObject:lazer];
        };
        
        addLazer(0,0, OrientationRight, ColorYellow);
        addLazer(0,1, OrientationDown, ColorBlue);
        addLazer(5,0, OrientationLeft, ColorRed);
        addLazer(1,4, OrientationUp, ColorYellow);
        
        _lazers=[NSSet setWithArray:[lazers copy]];
    }
    return _lazers;
}

@end
