import 'package:easy_localization/easy_localization.dart';

import '../../domain/entities/contact_channel.dart';
import '../../domain/entities/faq_item.dart';
import '../../domain/repositories/support_repository.dart';

/// Static, fully-localized content.
///
/// Question/answer/label text is resolved through `easy_localization` at load
/// time, so the data already carries the active-language strings (search and
/// display both operate on translated text). Swap the bodies with a remote data
/// source (Firebase / REST) later without touching the presentation layer.
class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl();

  @override
  Future<List<FaqItem>> getFaqs() async => [
        FaqItem(
          id: 'bilingual',
          category: FaqCategory.language,
          question: 'faq.items.bilingual.q'.tr(),
          answer: 'faq.items.bilingual.a'.tr(),
        ),
        FaqItem(
          id: 'offline',
          category: FaqCategory.operation,
          question: 'faq.items.offline.q'.tr(),
          answer: 'faq.items.offline.a'.tr(),
        ),
        FaqItem(
          id: 'whatsapp',
          category: FaqCategory.integration,
          question: 'faq.items.whatsapp.q'.tr(),
          answer: 'faq.items.whatsapp.a'.tr(),
        ),
        FaqItem(
          id: 'support_cost',
          category: FaqCategory.support,
          question: 'faq.items.support_cost.q'.tr(),
          answer: 'faq.items.support_cost.a'.tr(),
        ),
        FaqItem(
          id: 'training',
          category: FaqCategory.support,
          question: 'faq.items.training.q'.tr(),
          answer: 'faq.items.training.a'.tr(),
        ),
        FaqItem(
          id: 'security',
          category: FaqCategory.security,
          question: 'faq.items.security.q'.tr(),
          answer: 'faq.items.security.a'.tr(),
        ),
      ];

  @override
  Future<List<ContactChannel>> getChannels() async => [
        ContactChannel(
          id: 'wa_kw',
          type: ContactType.whatsapp,
          label: 'support.kuwait'.tr(),
          value: '+96566166102',
          display: '+965 6616 6102',
        ),
        ContactChannel(
          id: 'wa_eg',
          type: ContactType.whatsapp,
          label: 'support.egypt'.tr(),
          value: '+201033171715',
          display: '+20 10 3317 1715',
        ),
        ContactChannel(
          id: 'tel_kw_1',
          type: ContactType.phone,
          label: 'support.kuwait'.tr(),
          value: '+96522281418',
          display: '+965 2228 1418',
        ),
        ContactChannel(
          id: 'tel_kw_2',
          type: ContactType.phone,
          label: 'support.kuwait'.tr(),
          value: '+96566166102',
          display: '+965 6616 6102',
        ),
        ContactChannel(
          id: 'tel_eg',
          type: ContactType.phone,
          label: 'support.egypt'.tr(),
          value: '+201033171715',
          display: '+20 10 3317 1715',
        ),
        ContactChannel(
          id: 'mail_sales',
          type: ContactType.email,
          label: 'support.sales'.tr(),
          value: 'sales@theonesystemco.com',
          display: 'sales@theonesystemco.com',
        ),
        ContactChannel(
          id: 'mail_contact',
          type: ContactType.email,
          label: 'support.general_inquiries'.tr(),
          value: 'contact@theonesystemco.com',
          display: 'contact@theonesystemco.com',
        ),
      ];
}
