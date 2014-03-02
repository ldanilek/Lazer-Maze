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
#import "LMOptionsInfoViewController.h"
#import <GameKit/GameKit.h>

@interface LMOptionsViewController () <LMButtonDelegate, GKAchievementViewControllerDelegate>
@property LMOptionType optionInfoSelected;
@end

@implementation LMOptionsViewController

- (void)gameCenterVC:(UIViewController *)vc {
    [self presentViewController:vc animated:YES completion:^{
        self.gameCenterButton.text=@"Achievements";
    }];
}

- (void)authenticateLocalPlayer {
    GKLocalPlayer *localPlayer = [GKLocalPlayer localPlayer];
    if (localPlayer.isAuthenticated) {
        self.gameCenterButton.text=@"Achievements";
        [self showAchievements];
    } else {
        __weak GKLocalPlayer *weakLocalPlayer = localPlayer;
        localPlayer.authenticateHandler = ^(UIViewController *vc, NSError *error) {
            if (vc) {
                [self performSelector:@selector(gameCenterVC:) withObject:vc afterDelay:1];
            } else if (weakLocalPlayer.authenticated) {
                self.gameCenterButton.text=@"Achievements";
                //good. everything is connected
            } else {
                UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Game center cannot connect" message:[NSString stringWithFormat:@"Game center has error: %@", error] delegate:self cancelButtonTitle:@"Ok" otherButtonTitles:nil];
                [alert show];
                //not connected.
            }
        };
    }
}

- (IBAction)signIntoGameCenter {
    [self authenticateLocalPlayer];
}

- (IBAction)showAchievements {
    if ([(GKLocalPlayer *)[GKLocalPlayer localPlayer] isAuthenticated]) {
        GKAchievementViewController *achievements = [[GKAchievementViewController alloc] init];
        if (achievements) {
            achievements.achievementDelegate = self;
            [self presentViewController:achievements animated:YES completion:nil];
        }
    } else {
        [self authenticateLocalPlayer];
    }
}

- (void)achievementViewControllerDidFinish:(GKAchievementViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
}


- (IBAction)colorBlindInfo:(id)sender {
    self.optionInfoSelected=OptionColorblind;
    [self performSegueWithIdentifier:@"info" sender:sender];
}

- (IBAction)quickRotationInfo:(id)sender {
    self.optionInfoSelected=OptionQuickRotate;
    [self performSegueWithIdentifier:@"info" sender:sender];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"info"]) {
        LMOptionsInfoViewController *vc = segue.destinationViewController;
        vc.optionType=self.optionInfoSelected;
    }
}

#define RESET_TITLE @"Reset All Progress?"

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if ([[alertView title] isEqualToString:RESET_TITLE] && buttonIndex!=alertView.cancelButtonIndex) {
        [LMOptions resetProgress];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    self.colorBlind.on=[LMOptions colorBlind];
    self.quickRotation.on=[LMOptions quickRotate];
}

- (IBAction)quickRotation:(UISwitch *)sender {
    [LMOptions setQuickRotate:self.quickRotation.on];
}

- (IBAction)colorBlindChanged:(id)sender {
    [LMOptions setColorBlind:self.colorBlind.isOn];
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
    
    LMButtonView *gameCenterAchievements = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-resetProgressButtonSize.width/2, self.view.bounds.size.height-20-resetProgressButtonSize.height*2, resetProgressButtonSize.width, resetProgressButtonSize.height)];
    gameCenterAchievements.delegate=self;
    gameCenterAchievements.text=[(GKLocalPlayer *)[GKLocalPlayer localPlayer] isAuthenticated]?@"Achievements":@"Game Center";
    gameCenterAchievements.buttonColor=[UIColor greenColor];
    [self.view addSubview:gameCenterAchievements];
    self.gameCenterButton=gameCenterAchievements;
    
#if BETA
    UIButton *unlockButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    CGRect frame = self.resetProgressButton.frame;
    frame.origin.y-=80;
    
    unlockButton.frame = frame;
    [unlockButton setTitle:@"Unlock Levels" forState:UIControlStateNormal];
    [unlockButton addTarget:self action:@selector(unlockLevels:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:unlockButton];
#endif
    
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font=[UIFont fontWithName:LAZER_MAZE_FONT size:16];
    [self.view addSubview:menu];
    menu.delegate=self;
    menu.text=@"Menu";
    
}

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self menu:button];
    } else if ([button.text isEqualToString:@"Reset Progress"]) {
        [self resetProgress:button];
    } else if ([button.text isEqualToString:@"Achievements"]) {
        [self showAchievements];
    } else if ([button.text isEqualToString:@"Game Center"]) {
        [self authenticateLocalPlayer];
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
