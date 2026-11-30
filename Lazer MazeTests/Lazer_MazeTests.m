//
//  Lazer_MazeTests.m
//  Lazer MazeTests
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <XCTest/XCTest.h>
#import "../Lazer Maze/LMGame.h"
#import "../Lazer Maze/LMButton.h"
#import "../Lazer Maze/LMLazer.h"
#import "../Lazer Maze/LMGoal.h"

@interface Lazer_MazeTests : XCTestCase
@end

@implementation Lazer_MazeTests

- (void)testButtonCopyRetainsActivationAndLinkedObjects {
    LMButton *button = [[LMButton alloc] initWithLocationX:1 y:2 atOrientation:OrientationRight withColor:ColorRed];
    LMLazer *laser = [[LMLazer alloc] initWithLocationX:3 y:4 atOrientation:OrientationUp withColor:ColorRed];
    button.linkedObjects = [NSSet setWithObject:laser];
    [button addActivation:0.5];

    LMButton *copy = [button copy];

    XCTAssertNotIdentical(button, copy);
    XCTAssertEqualWithAccuracy(copy.activations, 0.5, 0.001);
    XCTAssertEqualObjects(copy.linkedObjects, button.linkedObjects);
    XCTAssertNotIdentical(copy.linkedObjects.anyObject, laser);
}

- (void)testResetRestoresGoalStateAndClearsSelection {
    LMGame *game = [[LMGame alloc] init];
    game.level = [[LMLevel alloc] initWithLevel:1 type:LMLevelFoggy];
    LMGoal *goal = game.goals.firstObject;
    NSOrderedSet *walls = game.walls;
    game.selectedObject = game.selectableObjects.firstObject;
    XCTAssertNotNil(game.selectedObject);
    XCTAssertGreaterThan(walls.count, 0);
    [goal addActivation:1];
    XCTAssertTrue(game.gameComplete);

    [game resetGame];

    XCTAssertNil(game.selectedObject);
    XCTAssertFalse(game.gameComplete);
    XCTAssertNotIdentical(game.goals.firstObject, goal);
    XCTAssertNotIdentical(game.walls.firstObject, walls.firstObject);
    XCTAssertTrue([game.allObjects containsObject:game.goals.firstObject]);
}

@end
