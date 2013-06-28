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

- (void)viewWillAppear:(BOOL)animated {
    self.grid.on=[LMOptions grid];
    self.colorBlind.on=[LMOptions colorBlind];
}

- (IBAction)gridChanged:(id)sender {
    [LMOptions setGrid:self.grid.isOn];
}

- (IBAction)colorBlindChanged:(id)sender {
    [LMOptions setColorBlind:self.colorBlind.isOn];
}

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)resetProgress:(id)sender {
    [LMOptions resetProgress];
}

@end
