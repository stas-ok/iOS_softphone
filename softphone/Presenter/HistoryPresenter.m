//
//  HistoryPresenter.m
//  softphone
//
//  Created by Anton Shavarin on 03/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "HistoryPresenter.h"

@implementation HistoryPresenter

+ (HistoryPresenter*) sharedPresenter {
    static HistoryPresenter *sharedPresenter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedPresenter = [[HistoryPresenter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedPresenter;
}

- (void) fillHistoryCell:(HistoryRecordTableViewCell*) cell WithData: (CallHistoryType*) history {
    NSString * detailText = nil;
    NSString * contactName = nil;
    
    ParsedUri * parsed = [history.uri parseUri];
    if( [parsed.displayName length])
    {
        NSString * digits = [parsed.displayName strippedDigits];
        if( digits.length < 10)
            contactName = parsed.displayName;
    }
    
    //DDLogDebug(@"HistoryType: %@",history.type);
    NSTimeInterval  duration = [history.duration floatValue];
    if( [history.type isEqualToString:kHistoryTypeIn])  {
        if (duration > 0) {
            [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"IncomingHistorySuccess"]];
        }
        else {
            [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"IncomingHistoryFail"]];
        }
    } else if( [history.type isEqualToString:kHistoryTypeOut ]) {
        if (duration > 0) {
            [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"OutgoingHistorySuccess"]];
        }
        else {
            [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"OutgoingHistoryFail"]];
        }
    } else if( [history.type isEqualToString:kHistoryTypeMissed ]) {
        [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"IncomingHistoryFail"]];
    } else if( [history.type isEqualToString: kHistoryTypeFailed ]) {
        [cell.calltypeRecordImageView setImage:[UIImage imageNamed:@"OutgoingHistoryFail"]];
    }
    
    cell.phoneRecordLabel.hidden = NO;
    
    cell.infoRecordButton.hidden = NO;
    
    
    cell.fullnameRecordLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:17.0f];
    
    NumberType * number = [DBManager.sharedManager numberForUri: history.uri];
    
    if( [number contact] )
    {
        if( [[[number contact] kind] isEqualToString: kVcardKindGroup] )
            cell.infoRecordButton.hidden = YES;
        Vcard *vcard = number.contact;
        contactName = vcard.fullName;
        if(!detailText) detailText = [number displayValue];
        
    }
    else
    {
        cell.infoRecordButton.hidden   = YES;
        if(!contactName)
        {
            NSString * digits = [parsed number];
            if( [digits length] > 0)
            {
                contactName = [[RMPhoneFormat instance] format: digits];
                NSString * domain = DBManager.sharedManager.accountSIP.hostname;
                if( [parsed.hostname isEqualToString: domain])
                {
                    cell.phoneRecordLabel.hidden = YES;
                }
                else if(digits.length< 10 && !detailText)
                {
                    detailText = [parsed AOR];
                }
            }
            else
                contactName = parsed.username;
        }
        if( !contactName )
            contactName = [parsed username];
        if(!detailText) detailText = [history.uri humanReadableURI];
        
        cell.fullnameRecordLabel.font  = [UIFont fontWithName:@"HelveticaNeue-Bold" size:17.0f];
        cell.fullnameRecordLabel.text  = [history.uri humanReadableURI];
    }
    
    if([cell.fullnameRecordLabel respondsToSelector:@selector(attributedText) ])
    {
        if (contactName != nil) {
            cell.fullnameRecordLabel.attributedText = [NSAttributedString higlightFirstWordInString: contactName withFont: cell.fullnameRecordLabel.font];
        }
    }
    else
    {
        cell.fullnameRecordLabel.text = contactName;
    }

    cell.phoneRecordLabel.text = detailText;
    
    static NSDateFormatter * todayFormatter = nil;
    if( todayFormatter == nil )
    {
        todayFormatter = [NSDateFormatter new];
        todayFormatter.timeStyle = NSDateFormatterShortStyle;
        todayFormatter.dateStyle = NSDateFormatterNoStyle;
    }
    
    static NSDateFormatter * yesterdayFormatter = nil;
    if( yesterdayFormatter == nil)
    {
        yesterdayFormatter = [NSDateFormatter new];
        yesterdayFormatter.timeStyle = NSDateFormatterShortStyle;
        yesterdayFormatter.dateStyle = NSDateFormatterShortStyle;
        yesterdayFormatter.doesRelativeDateFormatting = YES;
    }
    
    static NSDateFormatter * genericFormatter = nil;
    if( genericFormatter == nil )
    {
        genericFormatter = [NSDateFormatter new];
        genericFormatter.dateFormat = [NSDateFormatter dateFormatFromTemplate:@"dMMM, HH:mm" options:0 locale:[NSLocale currentLocale]];
    }
    
    NSDateFormatter * dateFormatter = genericFormatter;
    if( [history.time isToday])
    {
        dateFormatter = todayFormatter;
    }
    else if ( [history.time isYesterday] )
    {
        dateFormatter = yesterdayFormatter;
    }
    
    if( duration > 0)
    {
        NSString * timeUnit = NSLocalizedString(@"min", @"Short name for minutes") ;
        if( duration/60 < 1 )
        {
            timeUnit = NSLocalizedString(@"sec", @"Short name for seconds") ;
        }
        else
            duration = duration/60;
        //DDLogDebug(@"duration: %d %@", (NSInteger) round( duration ), timeUnit);
        cell.datetimeRecordLabel.text = [NSString stringWithFormat:@"%@ (%ld %@.)",
                                         [dateFormatter stringFromDate:history.time],
                                         (long) round( duration ),
                                         timeUnit];
    }
    else
    {
        cell.datetimeRecordLabel.text = [dateFormatter stringFromDate:history.time];
    }
}

- (void)fillHistoryCell:(CommonTableViewCell *)cell withVCard:(Vcard *)vcard andSearchString:(NSString *)searchString {
    cell.titleLabel.text = vcard.fullName;
    
    NSDictionary * matchingPhoneDictionary = [vcard phoneDictionaryForSearchString:searchString];
    
    if(matchingPhoneDictionary)
    {
        NSAttributedString * attrStr = [[BasicPresenter sharedPresenter] attributedStringForDetailsLabelWithSearch:searchString withPhoneDictionary:matchingPhoneDictionary];
        cell.detailLabel.textColor = StyleApp.defaultTextColor;
        if( [cell.detailLabel respondsToSelector:@selector(attributedText)])
        {
            cell.detailLabel.attributedText = attrStr;
        }
        else
            cell.detailLabel.text = [attrStr string];
    }
    
    [self setSearchCellStyle:cell];
}

-(void) setSearchCellStyle: (CommonTableViewCell*) cell {
    [self setCommonCellStyle:cell];
    [cell.disclosureImageView setHidden:YES];
}

// Duplicated with SettingsPresenter, fix this shit later
- (void) setCommonCellStyle: (UITableViewCell*) cell {
    [cell setBackgroundColor:StyleApp.editControlColor];
    [self setSeparatorForCell:cell];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    if ([cell isKindOfClass:[CommonTableViewCell class]]) {
        CommonTableViewCell* commonCell = (CommonTableViewCell*)cell;
        commonCell.detailLabel.textColor = StyleApp.defaultTextColor;
        commonCell.titleLabel.textColor = StyleApp.secondaryTextColor;
    }
    else {
        cell.detailTextLabel.textColor = StyleApp.defaultTextColor;
        if (cell.detailTextLabel == nil || cell.detailTextLabel.text == nil || [cell.detailTextLabel.text isEqualToString:@""]) {
            cell.textLabel.textColor = StyleApp.defaultTextColor;
        }
        else {
            cell.textLabel.textColor = StyleApp.secondaryTextColor;
        }
    }
}

// private
// Duplicated with SettingsPresenter, fix this shit later
- (void) setSeparatorForCell: (UITableViewCell*) cell {
    cell.preservesSuperviewLayoutMargins = false;
    cell.separatorInset = UIEdgeInsetsZero;
    cell.layoutMargins = UIEdgeInsetsZero;
}

@end
