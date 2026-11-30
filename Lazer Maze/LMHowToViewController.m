//
//  LMHowToViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMHowToViewController.h"
#import "LMHeaderLayout.h"
#import "LMButtonView.h"
#import "LMOptions.h"

@interface LMHowToViewController () <LMButtonDelegate>
@property (weak, nonatomic) LMButtonView *menuButton;
@property int easterEggCount;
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
    if (self.type==LMHowToInfo) {
        self.instructions.text = @"Lazer Maze is a game combining concepts about light into a fun format. Each level may contain the following objects:\n\n\tLazers\nA lazer of a certain color shoots a beam of light of that same color. Red (mostly harmless) lazers are always active, while other, more powerful lazers must be activated by buttons. Lazer beams bounce off objects of their color, or white, and are absorbed by objects of other colors. This absorbtion can cause things to happen. You can rotate lazers by tapping and dragging. Lazer beams fizzle out after a certain distance, depending on their wavelength.\n\n\tWalls\nA wall is an obstacle. It reflects lazer beams but cannot be moved or rotated.\n\n\tButtons\nButtons are rectangles set in the middle of walls. A button can be activated by an absorbed lazer beam. A button will activate certain lazers or doors, depending on the particular button.\n\n\tMirrors\nA mirror is a movable, rotatable object which can be very useful for bouncing lazers. Move a mirror by dragging it; rotate it by dragging near it. Colored mirrors will be destroyed if touched by lazer beams of higher wavelength. For example, red mirrors will be destroyed by blue lazer beams.\n\n\tDoors\nDoors swing open and shut when activated by buttons.\n\n\tGoals\nGoals are activated by absorbed lazer beams. The object of the game is to activate all of the goals.\n\n\tShare and Enjoy Lazer Maze!";
        
    } else if (self.type==LMAboutPhysicsInfo) {
        
        self.instructions.text = @"\tFirst of all, I do not endorse the spelling \"lazer\" over \"laser\" except when referencing this game. LASER stands for Light Amplification by Stimulated Emission of Radiation, whereas lazer has no meaning outside this game.\n\tLazer Maze is based on the classical wave pattern of light. In this model, light travels in straight lines, reflecting off of mirrors and other objects. An object's color is determined by the wavelengths of light it reflects, so a blue object will always reflect a blue laser. In Lazer Maze, the angle of incidence is always equal to the angle of reflection, which mimics the reflection of lasers off of very smooth surfaces. Hypothetically, lasers beams will continue forever. If you can see the beam, however, it is losing energy and therefore cannot go on forever. The premise of Lazer Maze is that the maze is misty. The mist enables beams to be seen, but eventually all energy is lost and the beam ends.\n\tThe wave pattern of light has been disproved, however. For a more accurate understanding of how lasers and light work, I recommend QED: The strange theory of light and matter. It is a short, easy-to-understand compilation of lectures by Richard Feynman on Quantum Electrodynamics.";
    }
    
    self.instructions.editable=NO;
    
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font=[UIFont fontWithName:LAZER_MAZE_FONT size:16];
    self.instructions.font = [UIFont fontWithName:LAZER_MAZE_FONT size:UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom? 29:19];
    [self.view addSubview:menu];
    menu.delegate=self;
    menu.text=@"Menu";
    self.menuButton=menu;
    
    UISwipeGestureRecognizer *swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(easterEgg:)];
    swipe.numberOfTouchesRequired=1;
    swipe.direction=UISwipeGestureRecognizerDirectionLeft;
    [self.dontPanic addGestureRecognizer:swipe];
    //UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(easterEgg:)];
    //[self.dontPanic addGestureRecognizer:press];
    self.dontPanic.userInteractionEnabled=YES;
    NSLog(@"dont panic:%@", self.dontPanic);
    
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect safe = LMHeaderSafeFrame(self.view);
    CGFloat leading = LMHeaderLeading(self.view);
    self.menuButton.frame = CGRectMake(leading, CGRectGetMinY(safe)+10, 60, 30);
    self.dontPanic.frame = CGRectMake(leading+70, CGRectGetMinY(safe), MAX(0, CGRectGetMaxX(safe)-leading-85), 50);
    self.instructions.frame = CGRectMake(CGRectGetMinX(safe), CGRectGetMinY(safe)+50, CGRectGetWidth(safe), MAX(0, CGRectGetHeight(safe)-50));
}

- (void)easterEgg:(UIGestureRecognizer *)gestureRecognizer {
    if (self.easterEggCount==5) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Would you like to unlock all Levels?" message:nil preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"No" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Yes" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [LMOptions unlockLevels];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
    
    self.easterEggCount++;
}

- (void)buttonPressed:(LMButtonView *)button {
    [self menu:button];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
