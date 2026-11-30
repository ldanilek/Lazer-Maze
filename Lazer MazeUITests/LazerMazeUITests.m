#import <XCTest/XCTest.h>

@interface LazerMazeUITests : XCTestCase
@end

@implementation LazerMazeUITests

- (void)attachScreenshotNamed:(NSString *)name {
    XCTAttachment *attachment = [XCTAttachment attachmentWithScreenshot:XCUIScreen.mainScreen.screenshot];
    attachment.name = name;
    attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:attachment];
}

- (void)testOpenFirstFoggyLevelAndSolveIt {
    self.continueAfterFailure = NO;
    XCUIApplication *app = [[XCUIApplication alloc] init];
    app.launchArguments = @[@"-Storage key for quick rotation", @"YES"];
    [app launch];

    XCUIElement *title = app.staticTexts[@"Lazer Maze"];
    XCTAssertTrue([title waitForExistenceWithTimeout:10]);
    XCTAssertGreaterThan(CGRectGetMinY(title.frame), CGRectGetWidth(app.frame) < 500 ? 40 : 20);
    [self attachScreenshotNamed:@"Main menu"];
    [app.buttons[@"Foggy"] tap];

    XCUIElement *firstLevel = app.buttons[@"1"];
    XCTAssertTrue([firstLevel waitForExistenceWithTimeout:5]);
    [self attachScreenshotNamed:@"Foggy level picker"];
    [firstLevel tap];

    XCUIElement *board = [app descendantsMatchingType:XCUIElementTypeAny][@"game-board"];
    XCTAssertTrue([board waitForExistenceWithTimeout:5]);
    XCUIElement *levelTitle = app.staticTexts[@"My First Lazer"];
    XCTAssertTrue(levelTitle.exists);
    XCTAssertFalse(CGRectIsEmpty(levelTitle.frame));
    XCTAssertTrue(CGRectContainsRect(app.frame, levelTitle.frame));
    XCTAssertGreaterThanOrEqual(CGRectGetMinY(levelTitle.frame), CGRectGetMaxY(app.buttons[@"Reset"].frame));
    XCTAssertLessThanOrEqual(CGRectGetMaxY(levelTitle.frame), CGRectGetMinY(board.frame));
    XCTAssertLessThan(CGRectGetMaxY(board.frame), CGRectGetMaxY(app.frame));
    XCTAssertEqualWithAccuracy(CGRectGetHeight(board.frame) / CGRectGetWidth(board.frame), 1.2, 0.01);
    XCTAssertTrue(app.buttons[@"Reset"].hittable);
    [self attachScreenshotNamed:@"Foggy level 1"];

    XCUICoordinate *laser = [board coordinateWithNormalizedOffset:CGVectorMake(.35, 5.5 / 12)];
    XCUICoordinate *goal = [board coordinateWithNormalizedOffset:CGVectorMake(.45, 4.5 / 12)];
    [laser pressForDuration:0.1 thenDragToCoordinate:goal];

    XCUIElement *replay = app.buttons[@"Replay"];
    XCTAssertTrue([replay waitForExistenceWithTimeout:5]);
    XCTAssertTrue(app.buttons[@"Next"].hittable);
    XCTAssertTrue(app.buttons[@"Share"].hittable);
    [self attachScreenshotNamed:@"First level completed"];
    [replay tap];
    XCTAssertTrue([board waitForExistenceWithTimeout:5]);
    XCTAssertFalse(replay.exists);
    [app.buttons[@"Menu"] tap];
    XCTAssertTrue([firstLevel waitForExistenceWithTimeout:5]);
    [app.buttons[@"Menu"] tap];
    XCTAssertTrue([title waitForExistenceWithTimeout:5]);
}

@end
