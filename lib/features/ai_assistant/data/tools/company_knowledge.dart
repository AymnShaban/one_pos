class CompanyTopic {
  const CompanyTopic({
    required this.id,
    required this.sources,
    required this.en,
    required this.ar,
  });

  final String id;
  final List<String> sources;
  final List<String> en;
  final List<String> ar;

  List<String> factsFor(String languageCode) => languageCode == 'ar' ? ar : en;
}

class CompanyKnowledge {
  const CompanyKnowledge._();

  static const String website = 'https://theonesystemco.com/';
  static const String snapshotDate = '2026-11-30';

  static const List<CompanyTopic> topics = [
    CompanyTopic(
      id: 'company',
      sources: ['${website}about-us/', website],
      en: [
        'TheOne System (ذا ون سيستم) builds specialized business-management software and technology solutions for companies in Kuwait, Egypt and Iraq.',
        'Experience since 2004 (22+ years).',
        'Platform highlights: secure database, online access, multiple companies on one platform, bilingual Arabic/English reports, WhatsApp and SMS integration, multi-year performance reports.',
        'Works online and offline (local network or cloud), with encryption and automatic backups.',
      ],
      ar: [
        'ذا ون سيستم تطوّر برامج متخصصة لإدارة الأعمال وتقدّم حلولًا تقنية للشركات في الكويت ومصر والعراق.',
        'خبرة منذ 2004 (أكثر من 22 سنة).',
        'مزايا المنصة: قاعدة بيانات آمنة، وصول أونلاين، عدة شركات من منصة واحدة، تقارير بالعربية والإنجليزية، ربط واتساب ورسائل SMS، وتقارير أداء لعدة سنوات.',
        'يعمل أونلاين وأوفلاين (شبكة محلية أو سحابة) مع تشفير ونسخ احتياطي تلقائي.',
      ],
    ),
    CompanyTopic(
      id: 'contact',
      sources: ['${website}contact-us/'],
      en: [
        'Kuwait head office: Hawalli, Tunis Street. Phones: +965 2228 1418, +965 6616 6102 (WhatsApp wa.me/96566166102).',
        'Egypt – Giza: 154 C, Office 2, Second Gate, Al Haram. Phone: +20 11 25727702.',
        'Egypt – Assiut: Mahmoud Rashwan Street. Phone: +20 11 59187197.',
        'Egypt main line / WhatsApp: +20 10 3317 1715 (wa.me/201033171715).',
        'Email: sales@theonesystemco.com (sales), contact@theonesystemco.com (support and general).',
      ],
      ar: [
        'المقر الرئيسي بالكويت: حولي، شارع تونس. هاتف: ‎+965 2228 1418 و‎+965 6616 6102 (واتساب wa.me/96566166102).',
        'مصر – الجيزة: 154 ج، مكتب 2، البوابة الثانية، الهرم. هاتف: ‎+20 11 25727702.',
        'مصر – أسيوط: شارع محمود رشوان. هاتف: ‎+20 11 59187197.',
        'الخط الرئيسي / واتساب مصر: ‎+20 10 3317 1715 (wa.me/201033171715).',
        'البريد: sales@theonesystemco.com للمبيعات، وcontact@theonesystemco.com للدعم والاستفسارات.',
      ],
    ),
    CompanyTopic(
      id: 'products',
      sources: [website],
      en: [
        'General Accounting: accounting for commercial, industrial and service companies.',
        'Beauty centers & salons: accounting, inventory, subscriptions and SMS.',
        'Clothing & apparel: purchases, quantity control, branch transfers and sales.',
        'Health clubs & gyms: accounting, POS, attendance and memberships.',
        'Clinics & medical centers: accounting, inventory and administration.',
        'Restaurants & cafés: accounting, assets, administration and order types (delivery, takeaway).',
        'Real estate: portfolio, contracts, tenants and payments.',
        'Concrete & construction: recording all financial operations (receipts, payments).',
        'Other services: app development, website design and CRM software.',
      ],
      ar: [
        'الحسابات العامة: إدارة حسابات الشركات التجارية والصناعية والخدمية.',
        'مراكز التجميل والصالونات: الحسابات والمخزون والاشتراكات ورسائل SMS.',
        'الملابس: المشتريات وضبط الكميات والتحويل بين الفروع والمبيعات.',
        'النوادي الصحية: الحسابات ونقاط البيع والحضور والعضويات.',
        'العيادات والمراكز الطبية: الحسابات والمخزون والإدارة.',
        'المطاعم والكافيهات: الحسابات والأصول والإدارة وأنواع الطلبات (توصيل، تيك أواي).',
        'العقارات: المحافظ والعقود والمستأجرين والمدفوعات.',
        'الخرسانة: تسجيل كل العمليات المالية (مقبوضات ومدفوعات).',
        'خدمات أخرى: تطوير التطبيقات وتصميم المواقع وبرامج CRM.',
      ],
    ),
    CompanyTopic(
      id: 'support',
      sources: ['${website}support/', website],
      en: [
        'A specialized technical support team helps install the software and solve problems.',
        'Channels: WhatsApp chat, direct phone call, and contact@theonesystemco.com for detailed requests and attachments.',
        'Support availability: 24/7 ongoing support. Contact-form replies within one business day.',
        'Training for the team at installation, plus tutorial videos and a user manual.',
        'First year of technical support is free from the installation date; renewal is available.',
      ],
      ar: [
        'فريق دعم فني متخصص يساعد في تثبيت البرنامج وحل أي مشكلة.',
        'القنوات: واتساب، اتصال مباشر، والبريد contact@theonesystemco.com للطلبات المفصلة والمرفقات.',
        'الدعم الفني متاح على مدار اليوم (24/7)، والرد على نموذج التواصل خلال يوم عمل واحد.',
        'تدريب شامل لفريق العمل عند التثبيت، مع فيديوهات تعليمية وكتيب استخدام.',
        'الدعم الفني مجاني لمدة عام كامل من تاريخ التركيب، ويمكن تجديد عقد الدعم.',
      ],
    ),
    CompanyTopic(
      id: 'pricing',
      sources: [website, '${website}support/'],
      en: [
        'No public price list: pricing is set per business needs (activity type, modules, users, branches, customization and support level).',
        'For a quote contact sales@theonesystemco.com or WhatsApp.',
      ],
      ar: [
        'لا توجد أسعار معلنة: السعر يُحدد حسب احتياجات النشاط (نوع النشاط، الوحدات، المستخدمين، الفروع، التخصيص ومستوى الدعم).',
        'لعرض سعر تواصل مع sales@theonesystemco.com أو واتساب.',
      ],
    ),
    CompanyTopic(
      id: 'policies',
      sources: ['${website}refund-policy/'],
      en: [
        'Purchase and activation follow the quote or contract; scope, licence duration and fees are disclosed before payment.',
        'Fully executed or activated services are not refundable unless the law or the agreement allows it.',
        'Renewal can be cancelled before the next renewal date; prepaid periods are not refunded.',
        'Custom development follows the contract and its milestones.',
      ],
      ar: [
        'الشراء والتفعيل يتمان وفق عرض السعر أو العقد، ويُوضَّح النطاق ومدة الترخيص والرسوم قبل الدفع.',
        'الخدمات المنفذة أو المفعلة بالكامل غير قابلة للاسترداد إلا إذا سمح القانون أو الاتفاق.',
        'يمكن إلغاء التجديد قبل موعد التجديد التالي، ولا تُسترد الفترات المدفوعة مسبقًا.',
        'التطوير الخاص يخضع للعقد ومراحله.',
      ],
    ),
  ];

  static List<String> get topicIds => [for (final t in topics) t.id];

  static CompanyTopic? byId(String? id) {
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }
}
