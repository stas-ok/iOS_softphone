//
//  VideoQualityTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "VideoQualityTableViewController.h"

@interface VideoQualityTableViewController ()

@end

@implementation VideoQualityTableViewController {

SettingsPresenter* settingsPresenter;
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = NSLocalizedString(@"Video quality", @"Video quality");
    [self.tableView registerNib:[UINib nibWithNibName:@"SwitcherTableViewCell" bundle:nil] forCellReuseIdentifier:@"switcher"];
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    settingsPresenter = [[SettingsPresenter alloc] init];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
    [self presetStyle];
}

// update after navigation
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData]; // to reload selected cell
}

- (void) presetStyle {
    [self.view setBackgroundColor:(UIColor * _Nullable)StyleApp.navigationColor];
    [self.tableView setBackgroundColor:(UIColor * _Nullable)StyleApp.navigationColor];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstaraint];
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
        return 3;
    }
    else {
        return 1;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return defaultTableRowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return defaultTableRowHeight;
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [settingsPresenter setSettingsHeaderStyle:view];
    
    // prevent all caps
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]] && [self respondsToSelector:@selector(tableView:titleForHeaderInSection:)]) {
        UITableViewHeaderFooterView *headerView = (UITableViewHeaderFooterView *)view;
        headerView.textLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    }
}


- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *sectionName;
    switch (section)
    {
        case 0:
            sectionName = NSLocalizedString(@"Network settings", @"Network settings");
            break;
        case 1:
            sectionName = NSLocalizedString(@"Codec settings", @"Codec settings");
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
        if (indexPath.row == 2) {
            SwitcherTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"switcher" forIndexPath:indexPath];
            
            cell.labelTitle.text = NSLocalizedString(@"Bitrate adaptation", @"Bitrate adaptation");
            BOOL isOn = [SettingsManager.sharedSettingsManager VideoBitrateDynamic];
            [cell.switcher setOn:isOn];
            cell.switcher.tag = 0;
            [settingsPresenter presetSwitcherCell:cell];
            [cell.switcher addTarget:self action:@selector(setSwitcherState:) forControlEvents: UIControlEventValueChanged];
            
            return cell;
        }
        else {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"detail" forIndexPath:indexPath];
            cell.detailTextLabel.font = [UIFont fontWithName:@"HelveticaNeue-Bold" size:12.0f];
            cell.detailTextLabel.textColor = UIColor.lightGrayColor;
            
            if (indexPath.row == 0) {
                cell.textLabel.text = NSLocalizedString(@"Bitrate WLAN", @"Bitrate WLAN");
                cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ kbps", [SettingsManager.sharedSettingsManager VideoBitrateWLAN]];
                [settingsPresenter setDisclosureCellStyle:cell];
            }
            else {
                cell.textLabel.text = NSLocalizedString(@"Bitrate 3G/4G", "Bitrate 3G/4G");
                cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ kbps",[SettingsManager.sharedSettingsManager VideoBitrate3G]];
                [settingsPresenter setDisclosureCellStyle:cell];
            }
            
            return cell;
        }
    }
    else {
        SwitcherTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"switcher" forIndexPath:indexPath];
        
        cell.labelTitle.text = @"H.263";
        BOOL isOn = [SettingsManager.sharedSettingsManager VideoCodecH263];
        [cell.switcher setOn:isOn];
        cell.switcher.tag = 1;
        [settingsPresenter presetSwitcherCell:cell];
        [cell.switcher addTarget:self action:@selector(setSwitcherState:) forControlEvents: UIControlEventValueChanged];
        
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
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            [self performSegueWithIdentifier:@"wlan" sender:self];
        }
        else if(indexPath.row == 1) {
            [self performSegueWithIdentifier:@"3g" sender:self];
        }
    }
}

- (void)setSwitcherState:(UISwitch*)sender
{
    BOOL state = [sender isOn];
    
    if ([sender tag] == 0) {
        [SettingsManager.sharedSettingsManager saveParameter:kVideoBitrateDynamic withValue:[NSNumber numberWithBool: state]];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
    else if([sender tag] == 1) {
        [SettingsManager.sharedSettingsManager saveParameter:kVideoCodecH263 withValue:[NSNumber numberWithBool:state]];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
}

#pragma mark - Navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"wlan"]) {
        SelectableItemTableViewController* vc = (SelectableItemTableViewController*)segue.destinationViewController;
        
        if (vc != nil) {
            vc.type = @"wlan";
        }
    }
    else if([segue.identifier isEqualToString:@"3g"]) {
        SelectableItemTableViewController* vc = (SelectableItemTableViewController*)segue.destinationViewController;
        
        if (vc != nil) {
            vc.type = @"3g";
        }
    }
}

@end
