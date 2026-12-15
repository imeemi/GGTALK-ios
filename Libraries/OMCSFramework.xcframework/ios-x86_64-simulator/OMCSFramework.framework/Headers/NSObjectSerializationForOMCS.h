//
//  NSObjectSerializationForOMCS.h
//  OMCSFramework
//
//  Created by Lawrence Zhang on 2022/9/12.
//  Copyright © 2022 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ICompactlySerializableForOMCS<NSObject>
@optional
//如果实现getSerializedProperties方法,serialize将根据给定的字符串数组对属性进行序列化, 但是只读的不会序列化, 注意如果实现了getSerializedProperties, 那么只会根据提供的属性列表进行序列化, 其余的属性不会进行序列化, 所以实现了此方法, 不能返回nil或空数组, 大小写敏感
-(nonnull NSArray<NSString*>*)getSerializedProperties;
//如果实现getUnserializedProperties方法,deserializeFromNSData将根据给定的字符串数组进行反序列化, 但是只读的不会反序列化. 如果实现getUnserializedProperties方法, 返回数组里面的所有属性名都不会进行反序列化, 大小写敏感
-(nonnull NSArray<NSString*>*)getUnserializedProperties;
@end

//此扩展用来序列化和反序列化对象. 如果是自定义对象进行序列化/反序列化, 根据property的名字进行排序, 一一序列化/反序列化, 所以在ios端必须和pc端的字段名字一致, 用来保证在序列化/反序列化时ios和pc的数据顺序是一致的, 如果反序列化失败, 将会返回无数据的NSData对象和值为Nil的NSObject
@interface NSObject(SerializationForOMCS)
//obj本身可以是自定义对象, 可以是NSString, 可以是NSData, NSNumber,NSArray, NSDictionary,UIImage, UIFont, SimpleFont, FLAnimatedImage(gif动画) 本身不支持struct, union和指针
//obj对象里的property成员不支持struct, union, 支持枚举类型, 反射为int型. 使用ESEnum要注意定义的类型NS_ENUM(NSInteger, UITextAlignment), 这样反射为long long
//支持NSDate, 支持NSArray, NSMutableArray, 支持NSDictionary, NSMutableDictionary(key只能为NSString), 支持NSString基本类型, 支持NSData基本类型, 支持NSNumber基础类型, 支持UIFont(内部转换为simpleFont), UIImage和FLAnimatedImage, 不支持byte*指向的数组, 不支持指针.
//不支持非kvc的属性, 如属性值是计算得出. 如果有此类属性, 请用方法代替, 否则序列化讲话出错, 返回值将是nil, 不支持循环引用, 不支持自己引用自己作为property
//如果是只读属性, 将不序列化
-(NSData * _Nullable )serializeForOMCS;

//反序列化NSData, 支持反序列化成为原生类型NSNumber, NSString,NSMutableString, NSArray, NSMutableArray, NSDictionary, NSMutableDictionary, NSData, NSMutableData, UIFont, SimpleFont, UIImage, FLAnimatedImage和自定义对象
//如果反序列化为NSArray, NSDictionary等容器类型, 使用反序列化时, 容器内必须有一个item, 作为示例对象, 如果没有, 将会抛出异常, 否则无法识别容器内是什么类型, 注意Array和Dictionary容器里保存的对象必须是同一种对象类型, 否则无法识别. NSDictionary的key必须是NSString类型.
//不支持非kvc的属性, 如属性值是计算得出. 如果有此类属性, 请用方法代替, 否则序列化讲话出错, 返回值将是nil, 不支持循环引用, 不支持自己引用自己作为property
//如果是只读属性, 将反序列化
-(NSObject* _Nullable)deserializeFromNSDataForOMCS:(NSData * _Nonnull)data;


@end
NS_ASSUME_NONNULL_END
