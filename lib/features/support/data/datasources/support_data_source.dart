import '../models/contact_channel.dart';
import '../models/faq_item.dart';

class SupportDataSource {
  const SupportDataSource();

  Future<List<FaqItem>> getFaqs() async => [
    const FaqItem(
      id: 'bilingual',
      category: FaqCategory.language,
      question: 'faq.items.bilingual.q',
      answer: 'faq.items.bilingual.a',
    ),
    const FaqItem(
      id: 'offline',
      category: FaqCategory.operation,
      question: 'faq.items.offline.q',
      answer: 'faq.items.offline.a',
    ),
    const FaqItem(
      id: 'whatsapp',
      category: FaqCategory.integration,
      question: 'faq.items.whatsapp.q',
      answer: 'faq.items.whatsapp.a',
    ),
    const FaqItem(
      id: 'support_cost',
      category: FaqCategory.support,
      question: 'faq.items.support_cost.q',
      answer: 'faq.items.support_cost.a',
    ),
    const FaqItem(
      id: 'training',
      category: FaqCategory.support,
      question: 'faq.items.training.q',
      answer: 'faq.items.training.a',
    ),
    const FaqItem(
      id: 'security',
      category: FaqCategory.security,
      question: 'faq.items.security.q',
      answer: 'faq.items.security.a',
    ),
  ];

  Future<List<ContactChannel>> getChannels() async => [
    const ContactChannel(
      id: 'wa_kw',
      type: ContactType.whatsapp,
      label: 'support.kuwait',
      value: '+96566166102',
      display: '+965 6616 6102',
    ),
    const ContactChannel(
      id: 'wa_eg',
      type: ContactType.whatsapp,
      label: 'support.egypt',
      value: '+201033171715',
      display: '+20 10 3317 1715',
    ),
    const ContactChannel(
      id: 'tel_kw_1',
      type: ContactType.phone,
      label: 'support.kuwait',
      value: '+96522281418',
      display: '+965 2228 1418',
    ),
    const ContactChannel(
      id: 'tel_kw_2',
      type: ContactType.phone,
      label: 'support.kuwait',
      value: '+96566166102',
      display: '+965 6616 6102',
    ),
    const ContactChannel(
      id: 'tel_eg',
      type: ContactType.phone,
      label: 'support.egypt',
      value: '+201033171715',
      display: '+20 10 3317 1715',
    ),
    const ContactChannel(
      id: 'mail_sales',
      type: ContactType.email,
      label: 'support.sales',
      value: 'sales@theonesystemco.com',
      display: 'sales@theonesystemco.com',
    ),
    const ContactChannel(
      id: 'mail_contact',
      type: ContactType.email,
      label: 'support.general_inquiries',
      value: 'contact@theonesystemco.com',
      display: 'contact@theonesystemco.com',
    ),
  ];
}
