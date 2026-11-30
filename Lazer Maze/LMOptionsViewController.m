//
//  LMOptionsViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMOptionsViewController.h"
#import "LMHeaderLayout.h"
#import "LMButtonView.h"
#import "LMOptions.h"
#import "LMOptionsInfoViewController.h"
#import <GameKit/GameKit.h>

@interface LMOptionsViewController () <LMButtonDelegate, GKGameCenterControllerDelegate>
@property LMOptionType optionInfoSelected;
@property (weak, nonatomic) LMButtonView *menuButton;
@end

@implementation LMOptionsViewController

- (void)authenticateLocalPlayer {
    GKLocalPlayer *localPlayer = GKLocalPlayer.localPlayer;
    if (localPlayer.isAuthenticated) {
        self.gameCenterButton.text=@"Achievements";
        [self showAchievements];
    } else {
        __weak typeof(self) weakSelf = self;
        localPlayer.authenticateHandler = ^(UIViewController *vc, NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                LMOptionsViewController *strongSelf = weakSelf;
                if (GKLocalPlayer.localPlayer.isAuthenticated) {
                    strongSelf.gameCenterButton.text = @"Achievements";
                } else if (strongSelf.viewIfLoaded.window && !strongSelf.presentedViewController) {
                    if (vc) {
                        [strongSelf presentViewController:vc animated:YES completion:nil];
                    } else if (error) {
                        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Game Center cannot connect" message:error.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
                        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
                        [strongSelf presentViewController:alert animated:YES completion:nil];
                    }
                }
            });
        };
    }
}

- (IBAction)signIntoGameCenter {
    [self authenticateLocalPlayer];
}

- (IBAction)showAchievements {
    if (GKLocalPlayer.localPlayer.isAuthenticated) {
        GKGameCenterViewController *achievements = [[GKGameCenterViewController alloc] initWithState:GKGameCenterViewControllerStateAchievements];
        achievements.gameCenterDelegate = self;
        [self presentViewController:achievements animated:YES completion:nil];
    } else {
        [self authenticateLocalPlayer];
    }
}

- (void)gameCenterViewControllerDidFinish:(GKGameCenterViewController *)viewController {
    [viewController dismissViewControllerAnimated:YES completion:nil];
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

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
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
    
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font=[UIFont fontWithName:LAZER_MAZE_FONT size:16];
    [self.view addSubview:menu];
    menu.delegate=self;
    menu.text=@"Menu";
    self.menuButton=menu;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect safe = self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat headerTop = CGRectGetMinY(LMHeaderSafeFrame(self.view));
    CGFloat leading = LMHeaderLeading(self.view);
    self.menuButton.frame = CGRectMake(leading, headerTop+10, 60, 30);
    CGFloat width = MIN(300, CGRectGetWidth(safe)-20);
    self.resetProgressButton.frame = CGRectMake(CGRectGetMidX(safe)-width/2, CGRectGetMaxY(safe)-50, width, 40);
    self.gameCenterButton.frame = CGRectOffset(self.resetProgressButton.frame, 0, -50);
    for (UIView *view in self.view.subviews) {
        if ([view isKindOfClass:UILabel.class] && [((UILabel *)view).text isEqualToString:@"Options"]) {
            view.frame = CGRectMake(leading+70, headerTop, MAX(0, CGRectGetMaxX(safe)-leading-85), 50);
        }
    }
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

- (IBAction)resetProgress:(id)sender {
    UIAlertController *confirmation = [UIAlertController alertControllerWithTitle:@"Reset All Progress?" message:@"You can't undo this action" preferredStyle:UIAlertControllerStyleAlert];
    [confirmation addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [confirmation addAction:[UIAlertAction actionWithTitle:@"Reset Progress" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [LMOptions resetProgress];
    }]];
    [self presentViewController:confirmation animated:YES completion:nil];
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
