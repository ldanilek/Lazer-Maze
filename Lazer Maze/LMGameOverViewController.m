//
//  LMGameOverViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/11/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMGameOverViewController.h"
#import "LMButtonView.h"

@interface LMGameOverViewController () <LMButtonDelegate>
@property (nonatomic) BOOL didShowResults;
@end

@implementation LMGameOverViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#define WIN_MESSAGE @"Congratulations, you beat level %d."
#define CHALLENGE_MESSAGE @"Congratulations, you won and completed the challenge!"

#define PLAY_AGAIN_MESSAGE @"Replay"
#define SELECT_LEVEL_MESSAGE @"Levels"
#define NEXT_LEVEL_MESSAGE @"Next"
#define SHARE_MESSAGE @"Share"
#define BUTTON_HEIGHT 40

- (void)share:(UIView *)button {
    NSString *format = self.challenge ? @"I just beat the challenge on level %d of Lazer Maze." : @"I just beat level %d of Lazer Maze.";
    NSMutableArray *items = [NSMutableArray arrayWithObjects:[NSString stringWithFormat:format, self.levelIndex],
                             [NSURL URLWithString:@"https://apps.apple.com/app/id827566393"], nil];
    if (self.screenshot.image) [items addObject:self.screenshot.image];
    UIActivityViewController *share = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
    share.popoverPresentationController.sourceView = button;
    share.popoverPresentationController.sourceRect = button.bounds;
    [self presentViewController:share animated:YES completion:nil];
}

- (void)buttonPressed:(LMButtonView *)button {
    
    NSString *buttonPressed = button.text;
    if ([buttonPressed isEqualToString:PLAY_AGAIN_MESSAGE]) {
        [self.delegate resetLevel];
    } else if ([buttonPressed isEqualToString:SELECT_LEVEL_MESSAGE]) {
        [self.delegate selectLevel];
    } else if ([buttonPressed isEqualToString:NEXT_LEVEL_MESSAGE]) {
        [self.delegate nextLevel];
    } else if ([buttonPressed isEqualToString:SHARE_MESSAGE]) {
        [self share:button];
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.view.backgroundColor=[UIColor blackColor];
    
    UIImageView *screenshot = [[UIImageView alloc] initWithImage:self.completedGameScreenshot];
    screenshot.contentMode=UIViewContentModeScaleAspectFit;
    [self.view addSubview:screenshot];
    CGPoint center = screenshot.center;
    center.y=self.view.bounds.size.height-screenshot.bounds.size.height/2;
    screenshot.center=center;
    self.screenshot=screenshot;
}

#define SIDE_PADDING 40
#define SIDE_BETWEEN_BUTTONS 30
#define TOP_PADDING 10
#define VERT_MESSAGE_TO_BUTTONS 10
#define MESSAGE_HEIGHT 35
#define TOP_BETWEEN_BUTTONS 10

#define MESSAGE @"Level %d Beaten!"
#define CHALLENGED_MESSAGE @"Level %d's Challenge Beaten"

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.didShowResults) return;
    self.didShowResults = YES;
    CGRect safe = self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat width = CGRectGetWidth(safe);
    CGFloat top = CGRectGetMinY(safe) + TOP_PADDING;
    CGFloat maxY = top+MESSAGE_HEIGHT+VERT_MESSAGE_TO_BUTTONS+2*BUTTON_HEIGHT+TOP_BETWEEN_BUTTONS;
    NSMutableSet *buttons = [NSMutableSet set];
    for (int i=0; i<4; i++) {
        CGFloat x = SIDE_PADDING;
        CGFloat buttonWidth = (width-2*SIDE_PADDING-SIDE_BETWEEN_BUTTONS)/2.;
        if (i%2) x = width-SIDE_PADDING-buttonWidth;
        BOOL bigReplayButton = !self.nextLevelExists && i==0;
        if (!self.nextLevelExists && i==1) continue;
        if (bigReplayButton) buttonWidth = width-2*SIDE_PADDING;
        LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(CGRectGetMinX(safe)+x, top+MESSAGE_HEIGHT+VERT_MESSAGE_TO_BUTTONS+(BUTTON_HEIGHT+TOP_BETWEEN_BUTTONS)*(i/2), buttonWidth, BUTTON_HEIGHT)];
        button.text=@[PLAY_AGAIN_MESSAGE, NEXT_LEVEL_MESSAGE, SELECT_LEVEL_MESSAGE, SHARE_MESSAGE][i];
        button.delegate=self;
        [buttons addObject:button];
        button.alpha=0;
        [self.view insertSubview:button belowSubview:self.screenshot];
    }
    
    UITextView *messageLabel = [[UITextView alloc] initWithFrame:CGRectMake(CGRectGetMinX(safe), top, width, MESSAGE_HEIGHT)];
    messageLabel.textAlignment=NSTextAlignmentCenter;
    messageLabel.text=[NSString stringWithFormat:(self.challenge?CHALLENGED_MESSAGE:MESSAGE), self.levelIndex];
    messageLabel.alpha=0;
    messageLabel.editable=NO;
    messageLabel.selectable=NO;
    messageLabel.backgroundColor=[UIColor clearColor];
    messageLabel.textColor=[UIColor whiteColor];
    messageLabel.font=[UIFont fontWithName:LAZER_MAZE_FONT size:20];
    [self.view addSubview:messageLabel];
    
    CGFloat freeSpace = MAX(0, CGRectGetMaxY(safe)-maxY);
    CGRect frame = CGRectMake(CGRectGetMinX(safe), maxY+freeSpace*.1, width, freeSpace*.8);
    
#define SCREENSHOT_ANIMATE_DURATION 1.
    [UIView animateWithDuration:SCREENSHOT_ANIMATE_DURATION animations:^{
        self.screenshot.frame=frame;
        self.screenshot.transform=CGAffineTransformMakeRotation(uniform(-.10, .10));//rotate a bit
        for (LMButtonView *button in buttons) {
            button.alpha=1;
        }
        messageLabel.alpha=1;
    } completion:^(BOOL complete){
        
    }];
}

@end
