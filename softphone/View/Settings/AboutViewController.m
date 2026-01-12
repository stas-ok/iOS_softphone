//
//  AboutViewController.m
//  softphone
//
//  Created by Anton Shavarin on 31/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AboutViewController.h"

@interface AboutViewController ()

@end

@implementation AboutViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = NSLocalizedString(@"About", @"About");
    // Do any additional setup after loading the view.
//    NSString* copyright = @"Copyright © Firma «Svetets LTD», 2018";
    NSDictionary* dic = [[NSBundle mainBundle] infoDictionary];
    NSString* version = [dic objectForKey:@"CFBundleShortVersionString"];
    NSString* buildVersion = [dic objectForKey:@"CFBundleVersion"];
//    NSString* platformName = [dic objectForKey:@"DTPlatformName"];
//    NSString* platformVersion = [dic objectForKey:@"DTPlatformVersion"];
//    NSString* versionString = NSLocalizedString(@"Version", @"Version");
    NSString* buildString = NSLocalizedString(@"Build", @"Build");
//    self.textViewMain.text = [NSString stringWithFormat:@"%@ \n %@ %@ %@ %@ \n %@: %@", copyright, versionString, version, buildString, buildVersion, platformName, platformVersion];
    // dirty hack, remove this later
    self.textViewMain.text = [NSString stringWithFormat:@"%@ \n %@ %@ %@ %@ %@", @"Copyright © Firma «Svetets LTD», 2018", NSLocalizedString(@"Version", @"Version"), version, buildString, buildVersion, @"«Телефон», операционная система iOS"];
    self.textViewMain.textContainerInset = UIEdgeInsetsMake(20, 20, 20, 20);
    [self presetStyle];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.textViewMain setBackgroundColor:StyleApp.navigationColor];
    [self.textViewMain setTextColor:StyleApp.defaultTextColor];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
