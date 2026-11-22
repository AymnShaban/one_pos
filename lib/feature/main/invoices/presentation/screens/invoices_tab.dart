part of '../../invoices_imports.dart';

class InvoicesTab extends StatelessWidget {
  const InvoicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF0F2F8),
      body: CustomScrollView(
        slivers: [
          HomeAppBar(isOnline: context.read<HomeBloc>().isOnline),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: UnderConstructionScreen(),
          ),
        ],
      ),
    );
  }
}
