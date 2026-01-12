//
//  AdvancedTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 31/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AdvancedTableViewController.h"

@interface AdvancedTableViewController ()

@end

@implementation AdvancedTableViewController

@synthesize settingsPresenter;

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.title = NSLocalizedString(@"Advanced", @"Advanced");
    
    settingsPresenter = [[SettingsPresenter alloc] init];
    // Remove bottom white lines
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.tableView];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    
    [self presetStyle];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return NSLocalizedString(@"History", @"History");
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    UILabel *myLabel = [[UILabel alloc] init];
    myLabel.frame = CGRectMake(20, 8, 320, 20);
    myLabel.font = [UIFont fontWithName:@"HelveticaNeue-Thin" size:14.0f];
    myLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    [myLabel setTextColor:StyleApp.defaultTextColor];
    
    UIView *headerView = [[UIView alloc] init];
    [headerView addSubview:myLabel];
    
    return headerView;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"custom" forIndexPath:indexPath];
    [cell.textLabel setText:NSLocalizedString(@"Clear call history", @"Clear call history")];
    
    [settingsPresenter setCommonCellStyle:cell];
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self clearCallHistoryTapped];
}

- (IBAction)clearCallHistoryTapped {
    [self showAlert];
}

- (void) showAlert {
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:NSLocalizedString(@"Warning", @"Warning")
                                          message:NSLocalizedString(@"ClearHistoryWarning", @"Confrim removing history")
                                          preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *action = [UIAlertAction
                             actionWithTitle:NSLocalizedString(@"Confirm", @"Confirm")
                             style:UIAlertActionStyleDefault
                             handler:^(UIAlertAction *action){
                                 DDLogDebug(@"ActionPhone action -> %@", action);
                                 [[DBManager sharedManager] resetCallHistory];
                                 
                             }];
    [alertController addAction:action];
    
    UIAlertAction *cancelAction = [UIAlertAction
                                   actionWithTitle:NSLocalizedString(@"Cancel", @"Cancel")
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction *action){
                                       DDLogDebug(@"Cancel action");
                                       
                                   }];
    [alertController addAction:cancelAction];
    alertController.preferredAction = action;
    
    [self presentViewController:alertController animated:YES completion:nil];
    
}

@end
