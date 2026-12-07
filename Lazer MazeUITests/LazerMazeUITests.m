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

    XCUIElement *foggy = app.buttons[@"Foggy"];
    XCTAssertTrue([foggy waitForExistenceWithTimeout:10]);
    [self attachScreenshotNamed:@"Main menu"];
    [foggy tap];

    XCUIElement *firstLevel = app.buttons[@"1"];
    XCTAssertTrue([firstLevel waitForExistenceWithTimeout:5]);
    [self attachScreenshotNamed:@"Foggy level picker"];
    [firstLevel tap];

    XCUIElement *board = [app descendantsMatchingType:XCUIElementTypeAny][@"game-board"];
    XCTAssertTrue([board waitForExistenceWithTimeout:5]);
    [self attachScreenshotNamed:@"Foggy level 1"];

    XCUICoordinate *laser = [board coordinateWithNormalizedOffset:CGVectorMake(.35, 5.5 / 12)];
    XCUICoordinate *goal = [board coordinateWithNormalizedOffset:CGVectorMake(.45, 4.5 / 12)];
    [laser pressForDuration:0.1 thenDragToCoordinate:goal];

    XCUIElement *replay = app.buttons[@"Replay"];
    XCTAssertTrue([replay waitForExistenceWithTimeout:5]);
    XCTAssertTrue(app.buttons[@"Next"].hittable);
    XCTAssertTrue(app.buttons[@"Share"].hittable);
    [self attachScreenshotNamed:@"First level completed"];
}

@end
