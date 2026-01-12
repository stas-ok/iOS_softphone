//
//  IncomingCallsTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 30/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "CommonSettingsTableViewController.h"

@interface CommonSettingsTableViewController ()

@end

@implementation CommonSettingsTableViewController

@synthesize settingsPresenter;

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = NSLocalizedString(@"Common Settings", @"Common Settings");
    
    settingsPresenter = [[SettingsPresenter alloc] init];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    
    // Remove bottom white lines
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.tableView];
    
    [self.tableView registerNib:[UINib nibWithNibName:@"SwitcherTableViewCell" bundle:nil] forCellReuseIdentifier:@"switcher"];
    [self presetStyle];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData]; // to reload selected cell
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 2;
    }
    else {
        return 1;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return defaultTableRowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return defaultTableRowHeight;
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [settingsPresenter setSettingsHeaderStyle:view];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *sectionName;
    switch (section)
    {
        case 0:
            sectionName = NSLocalizedString(@"Incoming calls", @"Incoming calls");
            break;
        case 1:
            sectionName = NSLocalizedString(@"Advanced", @"Advanced");
            break;
            // ...
        default:
            sectionName = @"";
            break;
    }
    return sectionName;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        if (indexPath.row == 1) {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"detail" forIndexPath:indexPath];
            
            cell.textLabel.text = NSLocalizedString(@"Ringtone", @"Ringtone");
            cell.detailTextLabel.text = [SettingsManager.sharedSettingsManager IncomingCallsRingtone];
            // kRingtone1, kRingtone2
            [settingsPresenter setDisclosureCellStyle:cell];
            
            return cell;
        }
        else {
            SwitcherTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"switcher" forIndexPath:indexPath];
            
            if (indexPath.row == 0) {
                cell.labelTitle.text = NSLocalizedString(@"Music", @"Music");
                [cell.switcher setOn:[SettingsManager.sharedSettingsManager IncomingCallsFlagMusic]];
                cell.switcher.tag = 0;
                [settingsPresenter presetSwitcherCell:cell];
                [cell.switcher addTarget:self action:@selector(setSwitcherState:) forControlEvents: UIControlEventValueChanged];
            }
            
            return cell;
        }
    }
    else {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"clean" forIndexPath:indexPath];
        
        [cell.textLabel setText:NSLocalizedString(@"Clear call history", @"Clear call history")];
        
        [settingsPresenter setCommonCellStyle:cell];
        return cell;
    }
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    ////////////////////////////////////////////////////////////
    // Set cell edges MUST be called here and not in
    // cellForRowAtIndexpath or it won't work on some devices
    ////////////////////////////////////////////////////////////
    [settingsPresenter setCellEdges:cell forTableView:tableView andIndexPath:indexPath];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0 && indexPath.row == 1) {
        [self performSegueWithIdentifier:@"ringtone" sender:self];
    }
    // clear call history
    else if(indexPath.section == 1) {
        [self clearCallHistoryTapped];
    }
}

- (void)setSwitcherState:(UISwitch*)sender
{
    BOOL state = [sender isOn];
    
    if ([sender tag] == 0) {
        [SettingsManager.sharedSettingsManager saveParameter:kIncomingCallsFlagMusic withValue: [NSNumber numberWithBool:state]];
        [SettingsManager.sharedSettingsManager saveSettings];
        
//        if (@available(iOS 10.0, *)) {
//            // release callkitmanager singleton & reinitialize
//            [[AppDelegate.shared.voip callKit] setupWithAppName:@"РТ Телефон"
//                                    supportsVideo:YES
//                          actionNotificationBlock:^(CXCallAction * action, CallActionType actionType) {
//                              DDLogDebug(@"action - %@ actionType %ld",action ,(long)actionType);
//                          }];
//        } else {
//            // Fallback on earlier versions
//        }
    }
    else if([sender tag] == 1) {
        [SettingsManager.sharedSettingsManager saveParameter:kIncomingCallsFlagVibration withValue:[NSNumber numberWithBool:state]];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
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

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"ringtone"]) {
        SelectableItemTableViewController* vc = segue.destinationViewController;
        
        vc.type = @"ringtone";
    }
}

@end
