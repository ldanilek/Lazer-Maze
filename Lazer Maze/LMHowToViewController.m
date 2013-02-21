//
//  LMHowToViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMHowToViewController.h"

@interface LMHowToViewController ()

@end

@implementation LMHowToViewController

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad
{
    self.instructions.text = @"Don't Panic!\nLazer Maze is a game combining concepts about light into a fun format. There are only five parts to each game.\n\tLazers\nA lazer of a certain color shoots a beam of light of that same color. Blue and yellow lazers have to be activated by buttons, while yed lazers are always active. Lazer beams bounce off objects of the same color, or white, and are absorbed by objects other colors. This absorbtion can cause things to happen. You can rotate lazers by tapping on them and dragging the slider that appears, or by tapping on them and twisting your fingers on the screen. Lazer beams fizzle out after a certain distance, depending on their power. Blue lazers are most powerful, then yellow and finally red is the weakest color.\n\tButtons\nButtons are rectangles stuck in the middle of a wall. A button is activated by an absorbed lazer beam. A button will activate certain lazers, depending on the particular button. You cannot change buttons directly.\n\tWalls\nA wall is an obstacle. It gets in the way and you need to go around it.\n\tMirrors\nA mirror is a movable, rotatable object which can be very useful for bouncing lazers. Move a mirror by dragging it or tapping on it and using the arrow keys that appear. Mirrors which absorb blue light will be destroyed; blue lazers are very powerful.\n\tGoals\nGoals look like colored circles. The object of the game is to activate all of the goals. A goal is activated when it is absorbing a lazer.\n\tEnjoy playing Lazer Maze!";
    self.instructions.editable=NO;
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
