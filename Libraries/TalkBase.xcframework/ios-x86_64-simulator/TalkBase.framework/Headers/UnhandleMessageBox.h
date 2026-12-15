//
//  UnhandleMessageBox.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2020/11/19.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>

NS_ASSUME_NONNULL_BEGIN
@protocol UnhandleMessageBoxDelegate;
@class OrayTalkParameter3<__covariant Type1: id, __covariant Type2: id, __covariant Type3: id>;
@class OrayTalkParameter4<__covariant Type1: id, __covariant Type2: id, __covariant Type3: id, __covariant Type4: id>;
@interface UnhandleMessageBox: NSObject<NSCoding>
{
    @protected
    NSLock* messageLock;
}
@property(nonatomic, readonly)NSUInteger count;
@property(nonatomic,weak)NSObject<UnhandleMessageBoxDelegate>* delegate;

@end

@interface UnhandleFriendMessageBox<T1, T2, T3, T4> : UnhandleMessageBox
{
    NSMutableArray<OrayTalkParameter4<T1, T2, T3, T4>*>* messageList;
}
@property(nonatomic, copy)NSString* user;
@property(nonatomic, readonly)NSUInteger count;
-(id)initByUser:(NSString*)userID;
-(void)addMessageObject:(OrayTalkParameter4<T1, T2, T3, T4>*)msgObj;
-(NSArray<OrayTalkParameter4<T1, T2, T3, T4>*>*)removeMessageObjectsFromList;
-(OrayTalkParameter4<T1, T2, T3, T4>*)removeMessageObjectAtIndex:(NSUInteger)index;
-(OrayTalkParameter4<T1, T2, T3, T4>*)lastMessageObject;
-(NSArray<OrayTalkParameter4<T1, T2, T3, T4>*>*)filteredArrayUsingPredicate:(NSPredicate*)predicate;
@end

@interface UnhandleGroupMessageBox<T1, T2, T3> : UnhandleMessageBox
{
    NSMutableArray<OrayTalkParameter3<T1, T2, T3> *> *messageList;
}
@property(nonatomic, copy)NSString* group;

-(id)initByGroup:(NSString*)groupID;
-(void)addMessageObject:(OrayTalkParameter3<T1, T2, T3>*)msgObj;
-(NSArray<OrayTalkParameter3<T1, T2, T3>*>*)removeMessageObjectsFromList;
-(OrayTalkParameter3<T1, T2, T3>*)removeMessageObjectAtIndex:(NSUInteger)index;
-(OrayTalkParameter3<T1, T2, T3>*)lastMessageObject;
@end

NS_ASSUME_NONNULL_END
