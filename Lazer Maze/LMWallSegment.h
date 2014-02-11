//
//  LMWallSegment.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

typedef enum {
    LMWall,
    LMWindow,
    LMReflectiveWindow
} LMWallType;

@interface LMWallSegment : LMObject <NSCopying>

@property LMWallType wallType;

//designated is init

@end
