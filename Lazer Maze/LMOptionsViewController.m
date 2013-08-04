//
//  LMOptionsViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMOptionsViewController.h"
#import "LMOptions.h"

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
#if BETA
    UIButton *unlockButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    CGRect frame = self.resetProgressButton.frame;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        frame.origin.x+=150;
    } else {
        frame.origin.y+=80;
    }
    
    unlockButton.frame = frame;
    [unlockButton setTitle:@"Unlock Levels" forState:UIControlStateNormal];
    [unlockButton addTarget:self action:@selector(unlockLevels:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:unlockButton];
#endif
}

- (void)unlockLevels:(UIButton *)sender {
    [LMOptions unlockLevels];
}

- (IBAction)resetProgress:(id)sender {
    UIAlertView *confirmation = [[UIAlertView alloc] initWithTitle:RESET_TITLE message:@"You can't undo this action" delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Reset Progress", nil];
    [confirmation show];
}

@end
