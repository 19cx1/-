# مواقيتي (Mawaqiti)

## الطريقة 1: XcodeGen (الأسرع)
1. على الـ Mac: `brew install xcodegen`
2. داخل مجلد المشروع: `xcodegen generate`
3. افتح `Mawaqiti.xcodeproj`
4. Signing & Capabilities → اختر Team (Apple ID الخاص بك) وغيّر Bundle ID
5. وصّل الآيباد → Run

## الطريقة 2: يدوياً
1. Xcode → New Project → iOS App (SwiftUI)، الاسم Mawaqiti
2. احذف ContentView و App الافتراضيين، واسحب كل ملفات مجلد `Mawaqiti/*.swift`
3. Info → أضف المفتاح `NSLocationWhenInUseUsageDescription`
4. Deployment Target = iOS 16.0

## إنتاج ملف IPA
Product → Archive → Distribute App → Custom/Development (أو Ad Hoc) → Export.
(التوقيع المجاني ينتهي بعد 7 أيام؛ المدفوع سنة.)

## ملاحظات
- لا توجد مكتبات خارجية، الحساب الفلكي مكتوب في PrayerCalculator.swift
- الأذكار في AzkarView.swift قابلة للتعديل والإضافة
- راجع أوقات الصلاة مع تقويم بلدك الرسمي قبل الاعتماد عليها
