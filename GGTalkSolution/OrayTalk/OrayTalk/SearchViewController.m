//
//  SearchViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/5/22.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "SearchViewController.h"
@interface SearchViewController ()<UISearchBarDelegate, UITableViewDelegate>
{
    UISearchBar* searchBar;
    UITableView* tableView;
}
@end

@implementation SearchViewController

-(void)initComponents
{
    self.view.backgroundColor = UIColor.whiteColor;
    searchBar = [[UISearchBar alloc]init];
    searchBar.barTintColor = UIColor.whiteColor;
    searchBar.delegate = self;
    UITextField *searchField = [searchBar valueForKey:@"searchField"];
    searchField.backgroundColor = [UIColor colorWithRed:246.0/255 green:246.0/255 blue:246.0/255 alpha:1];
    searchField.layer.cornerRadius = 5;
    searchField.layer.masksToBounds = YES;
    [searchBar  setBackgroundImage:[UIImage new]];
    
    [self.view addSubview:searchBar];
    [searchBar mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).mas_offset(10);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(10);
        }
        maker.left.mas_equalTo(self.view);
        maker.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(30);
    }];
    [searchBar  setLeftPlaceholder: @"用户账号,姓名或组id"];
    
    tableView = [[UITableView alloc]init];
    tableView.delegate = self;
    tableView.hidden = YES;
    [self.view addSubview:tableView];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
