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
#import "../Lazer Maze/LMViewController.h"

@interface LMViewController (TutorialTesting)
- (UIView *)instructionSuperview;
@end

@interface Lazer_MazeTests : XCTestCase
@end

@implementation Lazer_MazeTests

- (void)testGameBoardStaysInsideResizedWindow {
    BOOL ipad = UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad;
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:
        ipad ? @"MainStoryboard_iPad" : @"MainStoryboard_iPhone" bundle:nil];
    LMViewController *game = [storyboard instantiateViewControllerWithIdentifier:@"Game"];
    [game loadLevel:1 type:LMLevelFoggy];

    // Load the game at full size before shrinking its view.
    UIView *view = game.view;
    CGFloat originalUnitWidth = game.unitWidth;
    view.frame = CGRectMake(0, 0, 320, 350);
    [view setNeedsLayout];
    [view layoutIfNeeded];

    UIView *board = nil;
    for (UIView *subview in view.subviews) {
        if ([subview.accessibilityIdentifier isEqualToString:@"game-board"]) {
            board = subview;
            break;
        }
    }
    XCTAssertNotNil(board);
    XCTAssertGreaterThan(board.frame.size.width, 0);
    XCTAssertGreaterThanOrEqual(board.frame.origin.y, 0);
    XCTAssertLessThanOrEqual(board.frame.origin.x + board.frame.size.width, view.bounds.size.width);
    XCTAssertLessThanOrEqual(board.frame.origin.y + board.frame.size.height, view.bounds.size.height);
    XCTAssertLessThan(game.unitWidth, originalUnitWidth);
    XCTAssertEqualWithAccuracy(game.unitWidth, game.unitHeight, 0.01);
    UITextView *tutorial = (UITextView *)[game instructionSuperview].subviews.lastObject;
    XCTAssertTrue([tutorial isKindOfClass:UITextView.class]);
    XCTAssertGreaterThanOrEqual(tutorial.frame.origin.x, 0);
    XCTAssertGreaterThanOrEqual(tutorial.frame.origin.y, 0);
    XCTAssertLessThanOrEqual(tutorial.frame.origin.x + tutorial.frame.size.width, board.bounds.size.width + 0.01);
    XCTAssertLessThanOrEqual(tutorial.frame.origin.y + tutorial.frame.size.height, board.bounds.size.height + 0.01);
    XCTAssertLessThanOrEqual([tutorial sizeThatFits:CGSizeMake(tutorial.bounds.size.width, CGFLOAT_MAX)].height,
                             tutorial.bounds.size.height + 0.01);
    if (ipad) {
        UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:view.bounds.size];
        UIImage *image = [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
            [view.layer renderInContext:context.CGContext];
        }];
        XCTAttachment *attachment = [XCTAttachment attachmentWithImage:image];
        attachment.name = @"Tutorial after resizing to 320 points";
        attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
        [self addAttachment:attachment];
    }
    [game goToMenu:nil];
}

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
