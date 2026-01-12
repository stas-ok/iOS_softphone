//
//  ConstactsPresenter.m
//  softphone
//
//  Created by Anton Shavarin on 25/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "ContactsPresenter.h"

@implementation ContactsPresenter

+ (ContactsPresenter*) sharedPresenter {
    static ContactsPresenter *sharedPresenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedPresenter = [[ContactsPresenter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedPresenter;
}

- (UIView*) presetContactsHeaderView:(GroupContactTableViewCell*)cell ShouldDislosureBeSelected:(BOOL)shouldDislosureBeSelected AllowsSectionTap:(BOOL)allowsSectionTap IsATC:(BOOL)isATC GroupType:(GroupType *)groupType andTag:(NSInteger)tag {
    CGRect frame = [cell frame];
    UIControl * view = [[UIControl alloc] initWithFrame:frame];
    [view setAutoresizesSubviews:YES];
    [cell setAutoresizingMask: (UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight) ];
    [view addSubview:cell];
    
    if(allowsSectionTap)
    {
        cell.disclosureButton.hidden = NO;
    }
    else
    {
        cell.disclosureButton.hidden = YES;
    }
    
    cell.disclosureButton.selected = shouldDislosureBeSelected;
    cell.fullnameLabel.text = @"";
    cell.fullnameLabel.font = [UIFont systemFontOfSize:16];
    cell.phoneButton.titleLabel.font = [UIFont systemFontOfSize:16];
    cell.phoneButton.hidden = YES;
    cell.groupCallButton.hidden = YES;
    
    if(isATC)
    {
        GroupType * group = groupType;
        NSArray * tel = [group.tels allObjects];
        NumberType * number = [tel firstObject];
        if( number)
        {
            ParsedUri * parsed = [number.uri parseUri];
            [cell.phoneButton setTitle: number.uri  forState:UIControlStateApplication];
            [cell.phoneButton setTitle:[parsed username] forState:UIControlStateNormal];
            cell.phoneButton.hidden = NO;
            cell.groupCallButton.hidden = NO;
        }
        cell.fullnameLabel.text = group.fullName;
        cell.fullnameLabel.textAlignment = NSTextAlignmentLeft;
        NSAssert( [cell.fullnameLabel.text length], @"Empty group %@. Numbers %@", group, group.participants);
    }
    [view setBackgroundColor: StyleApp.editControlColor];
    view.tag = tag;
    return view;
}

- (void) setHeaderBackgroundColor: (UIView*) view {
    UITableViewHeaderFooterView *tableViewHeaderFooterView = (UITableViewHeaderFooterView *)view;
    tableViewHeaderFooterView.backgroundView = ({
        UIView * view = [[UIView alloc] initWithFrame:tableViewHeaderFooterView.bounds];
        view.backgroundColor = StyleApp.navigationColor;
        view;
    });
}

- (void) setDetailsCell: (UITableViewCell*) cell {
    [cell setBackgroundColor:StyleApp.editControlColor];
    [self setSeparatorForCell:cell];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
}

// private
// Duplicates SettingsPresenter, fix later
- (void) setSeparatorForCell: (UITableViewCell*) cell {
    cell.preservesSuperviewLayoutMargins = false;
    cell.separatorInset = UIEdgeInsetsZero;
    cell.layoutMargins = UIEdgeInsetsZero;
}

- (void) setContactCell: (ContactTableViewCell*) cell withVcard:(Vcard*) vcard {
    [cell setBackgroundColor:StyleApp.navigationColor];
    [cell.fullnameLabel setTextColor:StyleApp.defaultTextColor];
    cell.fullnameLabel.text = vcard.fullName;
    
    [cell.detailLabel setHidden:YES];
    cell.fullnameToSuperviewTopConstraint.constant = 11.5f;
    [self setImageIfPossbile:cell Vcard:vcard];
}

- (void) setContactCell: (ContactTableViewCell*) cell withVcard:(Vcard*) vcard WithSearchString: (NSString*) searchString {
    
    [cell setBackgroundColor:StyleApp.navigationColor];
    [cell.fullnameLabel setTextColor:StyleApp.defaultTextColor];
    [cell.detailLabel setTextColor:StyleApp.defaultTextColor];
    
    NSString * title = vcard.fullName;
    cell.detailTextLabel.hidden = YES;
    
    NSMutableAttributedString * attrString = [[NSMutableAttributedString alloc] initWithString:title];
    NSArray * words = [searchString componentsSeparatedByString:@" "];
    [attrString beginEditing];
    for( NSString * word in words)
    {
        NSRange matchingRange = [title rangeOfString:word options:NSCaseInsensitiveSearch];
        if( matchingRange.length )
        {
            [attrString addAttribute: NSFontAttributeName
                               value:[UIFont fontWithName:@"HelveticaNeue-Bold" size:18.0f]
                               range:matchingRange];
            
        }
    }
    [attrString endEditing];
    
    NSDictionary * matchingPhoneDictionary = [vcard phoneDictionaryForSearchString:searchString ];
    if(matchingPhoneDictionary)
    {
        cell.detailLabel.hidden = NO;
        NSAttributedString * as = [[BasicPresenter sharedPresenter] attributedStringForDetailsLabelWithSearch:searchString withPhoneDictionary:matchingPhoneDictionary];
        if( [cell.detailLabel respondsToSelector:@selector(attributedText)])
        {
            cell.detailLabel.attributedText = as;
        }
        else
            cell.detailLabel.text = [as string];
    }
    if( [cell.fullnameLabel respondsToSelector:@selector(attributedText)])
        cell.fullnameLabel.attributedText = attrString;
    else
        cell.fullnameLabel.text = [attrString string];
    
    [self setImageIfPossbile:cell Vcard:vcard];
}

// private
- (void) setImageIfPossbile: (ContactTableViewCell*) cell Vcard: (Vcard*) vcard {
    if([vcard.categoryTypes containsObject: kDomainContactType]) {
        if (cell.statusImageView) {
            if([vcard.presence boolValue] == YES) {
                UIImage * img = [[AppDelegate shared].impp presenceImageForUri: vcard.imppUri];
                if (img != nil) {
                    [cell.statusImageView setImage: img];
                    [cell.statusImageView setHidden:NO];
                }
                else {
                    [cell.statusImageView setHidden:YES];
                }
            }
            else {
                [cell.statusImageView setHidden:YES];
            }
        }
        else {
            [cell.statusImageView setHidden:YES];
        }
    }
    else {
         [cell.statusImageView setHidden:YES];
    }
}

- (void) setCardProfileCellStyle: (UITableViewCell*) cell {
    [cell setBackgroundColor:StyleApp.navigationColor];
}

- (void) setSwitcherStyle: (UISwitch*) switchButton {
    [switchButton setTintColor:StyleApp.greenColor];
    [switchButton setOnTintColor:StyleApp.greenColor];
}

@end
