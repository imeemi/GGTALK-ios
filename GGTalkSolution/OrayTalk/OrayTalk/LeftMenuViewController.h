//
//  DEMOMenuViewController.h
//  RESideMenuExample
//
//  Created by Roman Efimov on 10/10/13.
//  Copyright (c) 2013 Roman Efimov. All rights reserved.
//


#import <UIKit/UIKit.h>
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <TalkBase/TalkBase-Swift.h>
@interface UISettingsTableViewCell: UITableViewCell
-(void)setDataModel:(id<IOrayTalkUser>)user index:(NSUInteger)index firstTableView:(BOOL)firstTableViewFlag showArrow:(BOOL)flag;
@end
@interface LeftMenuViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
-(void)reloadSecondTableView;
@end


