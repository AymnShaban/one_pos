import '../entities/contact_channel.dart';
import '../entities/faq_item.dart';

abstract class SupportRepository {
  Future<List<FaqItem>> getFaqs();
  Future<List<ContactChannel>> getChannels();
}
