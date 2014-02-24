//
//  LMGameOverViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/11/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMGameOverViewController.h"
#import "LMButtonView.h"

#import <Social/Social.h>

@interface LMGameOverViewController () <LMButtonDelegate>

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
#define FACEBOOK_MESSAGE @"Facebook"

#define BUTTON_HEIGHT 40

- (void)buttonPressed:(LMButtonView *)button {
    
    NSString *buttonPressed = button.text;
    if ([buttonPressed isEqualToString:PLAY_AGAIN_MESSAGE]) {
        [self.delegate resetLevel];
    } else if ([buttonPressed isEqualToString:SELECT_LEVEL_MESSAGE]) {
        [self.delegate selectLevel];
    } else if ([buttonPressed isEqualToString:NEXT_LEVEL_MESSAGE]) {
        [self.delegate nextLevel];
    } else if ([buttonPressed isEqualToString:FACEBOOK_MESSAGE]) {
        [self postToFacebook:button];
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
    CGFloat width = self.view.bounds.size.width;
    CGFloat maxY;
    BOOL facebookAvailable = [SLComposeViewController isAvailableForServiceType:SLServiceTypeFacebook];
    NSMutableSet *buttons = [NSMutableSet set];
    for (int i=0; i<3+facebookAvailable; i++) {
        CGFloat x = SIDE_PADDING;
        CGFloat buttonWidth = (width-2*SIDE_PADDING-SIDE_BETWEEN_BUTTONS)/2.;
        if (i%2) x = width-SIDE_PADDING-buttonWidth;
        BOOL bigReplayButton = !self.nextLevelExists && i==0;
        if (!self.nextLevelExists && i==1) x=width+20;//out of the way
        if ((!facebookAvailable && i==2) || bigReplayButton) buttonWidth = width-2*SIDE_PADDING;
        LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(x, TOP_PADDING+MESSAGE_HEIGHT+VERT_MESSAGE_TO_BUTTONS+(BUTTON_HEIGHT+TOP_BETWEEN_BUTTONS)*(i/2), buttonWidth, BUTTON_HEIGHT)];
        maxY=MAX(maxY, button.frame.origin.y+button.frame.size.height);
        button.text=@[PLAY_AGAIN_MESSAGE, NEXT_LEVEL_MESSAGE, SELECT_LEVEL_MESSAGE, FACEBOOK_MESSAGE][i];
        button.delegate=self;
        [buttons addObject:button];
        button.alpha=0;
        [self.view insertSubview:button belowSubview:self.screenshot];
    }
    
    CGFloat messageWidth = width;
    UITextView *messageLabel = [[UITextView alloc] initWithFrame:CGRectMake(width/2-messageWidth/2, TOP_PADDING, messageWidth, MESSAGE_HEIGHT)];
    messageLabel.textAlignment=NSTextAlignmentCenter;
    messageLabel.text=[NSString stringWithFormat:(self.challenge?CHALLENGED_MESSAGE:MESSAGE), self.levelIndex];
    messageLabel.alpha=0;
    messageLabel.editable=NO;
    messageLabel.selectable=NO;
    messageLabel.backgroundColor=[UIColor clearColor];
    messageLabel.textColor=[UIColor whiteColor];
    messageLabel.font=[UIFont fontWithName:LAZER_MAZE_FONT size:20];
    [self.view addSubview:messageLabel];
    
    CGRect frame = self.screenshot.frame;
    CGFloat freeSpace = self.view.bounds.size.height-maxY;
    frame.size.height = freeSpace*.8;//reduce it a bit so things don't look squased
    frame.origin.y=maxY+freeSpace*.1;
    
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

//facebook post format with %d levelIndex
#define FACEBOOK_POST @"I just beat level %d of Lazer Maze."
#define FACEBOOK_POST_CHALLENGE @"I just beat the challenge on level %d of Lazer Maze."

//http://www.appcoda.com/ios-programming-101-integrate-twitter-and-facebook-sharing-in-ios-6/
- (IBAction)postToFacebook:(id)sender {
    if([SLComposeViewController isAvailableForServiceType:SLServiceTypeFacebook]) {
        SLComposeViewController *controller = [SLComposeViewController composeViewControllerForServiceType:SLServiceTypeFacebook];
        
        [controller setInitialText:[NSString stringWithFormat:(self.challenge?FACEBOOK_POST_CHALLENGE:FACEBOOK_POST), self.levelIndex]];
        [self presentViewController:controller animated:YES completion:Nil];
    }
}

@end
