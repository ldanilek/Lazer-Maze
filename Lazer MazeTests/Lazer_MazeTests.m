//
//  Lazer_MazeTests.m
//  Lazer MazeTests
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <XCTest/XCTest.h>
#import "../Lazer Maze/LMButton.h"
#import "../Lazer Maze/LMLazer.h"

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

@end
