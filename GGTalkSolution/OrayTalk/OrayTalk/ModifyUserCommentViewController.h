//
//  ModifyUserCommentViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/5/1.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <TalkBase/TalkBase-Swift.h>
@protocol ModifyUserCommenctDelegate<NSObject>
@optional
-(void)confirmOrCancelButtonTouched:(id)button confirmed:(BOOL)flag commentName:(NSString*)commentName;
@end
@interface ModifyUserCommentViewController : UIViewController
@property(nonatomic, strong)id<IOrayTalkUnit> unitInfo;
@property(nonatomic, strong)UITextField *text;
@property(nonatomic, weak)id<ModifyUserCommenctDelegate> modifyUserCommentDelegate;
@end
