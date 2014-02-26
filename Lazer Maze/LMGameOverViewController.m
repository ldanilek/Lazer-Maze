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

@interface LMGameOverViewController () <LMButtonDelegate, UIActionSheetDelegate>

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
#define SHARE_FACEBOOK_MESSAGE @"Facebook"
#define SHARE_TWITTER_MESSAGE @"Twitter"
#define SHARE_SINAWEIBO_MESSAGE @"Sina Weibo"
#define SHARE_TENCENTWEIBO_MESSAGE @"Tencent Weibo"

#define BUTTON_HEIGHT 40

- (NSArray *)shareMessages {
    NSMutableArray *messages = [NSMutableArray arrayWithObjects:nil];
    if ([SLComposeViewController isAvailableForServiceType:SLServiceTypeFacebook]) [messages addObject:SHARE_FACEBOOK_MESSAGE];
    if ([SLComposeViewController isAvailableForServiceType:SLServiceTypeTwitter]) [messages addObject:SHARE_TWITTER_MESSAGE];
    if ([SLComposeViewController isAvailableForServiceType:SLServiceTypeSinaWeibo]) [messages addObject:SHARE_SINAWEIBO_MESSAGE];
    if ([SLComposeViewController isAvailableForServiceType:SLServiceTypeTencentWeibo]) [messages addObject:SHARE_TENCENTWEIBO_MESSAGE];
    return [messages copy];
}

- (void)share:(UIView *)button {
    NSArray *messages = [self shareMessages];
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:(messages.count>0?messages[0]:nil), (messages.count>1?messages[1]:nil), (messages.count>2?messages[2]:nil),  (messages.count>3?messages[3]:nil), (messages.count>4?messages[4]:nil), (messages.count>5?messages[5]:nil), nil];
    [actionSheet showFromRect:button.frame inView:self.view animated:YES];
}

//facebook post format with %d levelIndex
#define POST @"I just beat level %d of Lazer Maze."
#define POST_CHALLENGE @"I just beat the challenge on level %d of Lazer Maze."
//http://www.appcoda.com/ios-programming-101-integrate-twitter-and-facebook-sharing-in-ios-6/

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=actionSheet.cancelButtonIndex) {
        NSString *message = [actionSheet buttonTitleAtIndex:buttonIndex];
        [self shareWithMessage:message];
    }
}

- (void)shareWithMessage:(NSString *)message {
    NSString *serviceType;
    if ([message isEqualToString:SHARE_FACEBOOK_MESSAGE]) {
        serviceType=SLServiceTypeFacebook;
    } else if ([message isEqualToString:SHARE_TWITTER_MESSAGE]) {
        serviceType=SLServiceTypeTwitter;
    } else if ([message isEqualToString:SHARE_SINAWEIBO_MESSAGE]) {
        serviceType=SLServiceTypeSinaWeibo;
    } else if ([message isEqualToString:SHARE_TENCENTWEIBO_MESSAGE]) {
        serviceType=SLServiceTypeTencentWeibo;
    }
    [self shareWithType:serviceType];
}

- (void)shareWithType:(NSString *)serviceType {
    if([SLComposeViewController isAvailableForServiceType:serviceType]) {
        SLComposeViewController *controller = [SLComposeViewController composeViewControllerForServiceType:serviceType];
        
        [controller setInitialText:[NSString stringWithFormat:(self.challenge?POST_CHALLENGE:POST), self.levelIndex]];
        [controller addImage:self.screenshot.image];
        [controller addURL:[NSURL URLWithString:@"https://itunes.apple.com/us/app/lazer-maze/id827566393?ls=1&mt=8"]];
        
        [self presentViewController:controller animated:YES completion:nil];
    } else {
        UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Not Available" message:[NSString stringWithFormat:@"%@ is not Available", serviceType] delegate:self cancelButtonTitle:@"Ok" otherButtonTitles:nil];
        [alertView show];
    }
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
    } else {
        NSArray *shareMessages = [self shareMessages];
        if ([shareMessages containsObject:buttonPressed]) {
            [self shareWithMessage:buttonPressed];
        }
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
    CGFloat maxY = TOP_PADDING+MESSAGE_HEIGHT+2*BUTTON_HEIGHT+TOP_BETWEEN_BUTTONS;
    NSArray *shareMessages = [self shareMessages];
    BOOL shareAvailable = MIN([shareMessages count],1);
    NSString *shareButtonText = SHARE_MESSAGE;
    if ([shareMessages count]==1) {
        shareButtonText=[shareMessages lastObject];
    }
    NSMutableSet *buttons = [NSMutableSet set];
    for (int i=0; i<3+shareAvailable; i++) {
        CGFloat x = SIDE_PADDING;
        CGFloat buttonWidth = (width-2*SIDE_PADDING-SIDE_BETWEEN_BUTTONS)/2.;
        if (i%2) x = width-SIDE_PADDING-buttonWidth;
        BOOL bigReplayButton = !self.nextLevelExists && i==0;
        if (!self.nextLevelExists && i==1) x=width+20;//out of the way
        if ((!shareAvailable && i==2) || bigReplayButton) buttonWidth = width-2*SIDE_PADDING;
        LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(x, TOP_PADDING+MESSAGE_HEIGHT+VERT_MESSAGE_TO_BUTTONS+(BUTTON_HEIGHT+TOP_BETWEEN_BUTTONS)*(i/2), buttonWidth, BUTTON_HEIGHT)];
        button.text=@[PLAY_AGAIN_MESSAGE, NEXT_LEVEL_MESSAGE, SELECT_LEVEL_MESSAGE, shareButtonText][i];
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
    
    frame.size.height = freeSpace*.8;//reduce it a bit so things don't look squashed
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

@end
