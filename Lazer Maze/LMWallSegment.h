//
//  LMWallSegment.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

//walls (and everything else) always do 100% reflection when beam is same color as wall
//other colors are never reflected
//walls absorb all others
//windows transmit all others
//tintedWindows transmit others with 50% superposition.
typedef enum {
    LMWall,
    LMWindow,
    LMTintedWindow
} LMWallType;

@interface LMWallSegment : LMObject <NSCopying>

@property LMWallType wallType;

//designated is init

@end

static LMWallType LMWallTypeMakeFromString(NSString *type) {
    if ([[type lowercaseString] containsSubstring:@"tinted"]||[[type lowercaseString] containsSubstring:@"translucent"]) {
        return LMTintedWindow;
    }
    if ([[type lowercaseString] containsSubstring:@"window"]||[[type lowercaseString] containsSubstring:@"transparent"]) {
        return LMWindow;
    }
    return LMWall;
}