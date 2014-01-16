//
//  LMOptionsViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMOptionsViewController.h"
#import "LMButtonView.h"
#import "LMOptions.h"

@interface LMOptionsViewController () <LMButtonDelegate>

@end

@implementation LMOptionsViewController

#define RESET_TITLE @"Reset All Progress?"

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if ([[alertView title] isEqualToString:RESET_TITLE] && buttonIndex!=alertView.cancelButtonIndex) {
        [LMOptions resetProgress];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    self.grid.on=[LMOptions grid];
    self.colorBlind.on=[LMOptions colorBlind];
    self.snapAngle.on=[LMOptions snapAngle];
}

- (IBAction)gridChanged:(id)sender {
    [LMOptions setGrid:self.grid.isOn];
}

- (IBAction)colorBlindChanged:(id)sender {
    [LMOptions setColorBlind:self.colorBlind.isOn];
}

- (IBAction)snapChanged:(id)sender {
    [LMOptions setSnapAngle:[sender isOn]];
}

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}



- (void)viewDidLoad {
    [super viewDidLoad];
    
    CGSize resetProgressButtonSize = CGSizeMake(300, 40);
    LMButtonView *resetProgressButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-resetProgressButtonSize.width/2, self.view.bounds.size.height-10-resetProgressButtonSize.height, resetProgressButtonSize.width, resetProgressButtonSize.height)];
    resetProgressButton.delegate=self;
    resetProgressButton.text=@"Reset Progress";
    [self.view addSubview:resetProgressButton];
    self.resetProgressButton=resetProgressButton;
    
#if BETA
    UIButton *unlockButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    CGRect frame = self.resetProgressButton.frame;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        frame.origin.x+=150;
    } else {
        frame.origin.y-=80;
    }
    
    unlockButton.frame = frame;
    [unlockButton setTitle:@"Unlock Levels" forState:UIControlStateNormal];
    [unlockButton addTarget:self action:@selector(unlockLevels:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:unlockButton];
#endif
    
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font=[UIFont systemFontOfSize:16];
    [self.view addSubview:menu];
    menu.delegate=self;
    menu.text=@"Menu";
    
}

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self menu:button];
    } else if ([button.text isEqualToString:@"Reset Progress"]) {
        [self resetProgress:button];
    }
}

- (void)unlockLevels:(UIButton *)sender {
    [LMOptions unlockLevels];
}

- (IBAction)resetProgress:(id)sender {
    UIAlertView *confirmation = [[UIAlertView alloc] initWithTitle:RESET_TITLE message:@"You can't undo this action" delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Reset Progress", nil];
    [confirmation show];
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
