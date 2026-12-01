part of '../../invoices_imports.dart';

class InvoicesTab extends StatelessWidget {
  const InvoicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xffF0F2F8),
      body: CustomScrollView(
        slivers: [
          HomeAppBar(),
          SliverFillRemaining(
            hasScrollBody: false,
            child: UnderConstructionScreen(),
          ),
        ],
      ),
    );
  }
}
