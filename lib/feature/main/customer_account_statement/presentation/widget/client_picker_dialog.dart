import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/helper/helper.dart';
import '../../../../../core/widgets/state_views/state_views.dart';
import 'client_statement_models.dart';

class ClientPickerDialog extends StatefulWidget {
  final List<Client> clients;
  final int? selectedClientId;
  final Function(int, String) onClientSelected;

  const ClientPickerDialog({
    super.key,
    required this.clients,
    required this.selectedClientId,
    required this.onClientSelected,
  });

  @override
  State<ClientPickerDialog> createState() => _ClientPickerDialogState();
}

class _ClientPickerDialogState extends State<ClientPickerDialog> {
  String searchQuery = '';

  List<Client> get filteredClients {
    if (searchQuery.isEmpty) return widget.clients;
    return widget.clients.where((client) =>
    client.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
        client.code.toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'select_client'.tr(),
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 400.h,
        child: Column(
          children: [
            _buildSearchBar(),
            SizedBox(height: 16.h),
            Expanded(
              child: filteredClients.isEmpty
                  ? AppEmptyView(
                      title: 'no_clients_found'.tr(),
                      icon: Icons.person_off,
                    )
                  : _buildClientList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'cancel'.tr(),
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value),
        decoration: InputDecoration(
          hintText: 'search_clients'.tr(),
          hintStyle: TextStyle(color: AppColors.textMuted),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.textMuted,
            size: 20.sp,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
        ),
      ),
    );
  }

  Widget _buildClientList() {
    return ListView.builder(
      itemCount: filteredClients.length,
      itemBuilder: (context, index) {
        final client = filteredClients[index];
        final isSelected = widget.selectedClientId == client.id;

        return ListTile(
          selected: isSelected,
          selectedTileColor: AppColors.blueBg,
          leading: CircleAvatar(
            backgroundColor: isSelected ? AppColors.blue : AppColors.backgroundColor,
            child: Text(
              client.name[0].toUpperCase(),
              style: TextStyle(
                color: isSelected ? AppColors.whiteColor : AppColors.textMuted,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            client.name,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.blue : AppColors.textDark,
            ),
          ),
          subtitle: Text(
            'Code: ${client.code}',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textMuted,
            ),
          ),
          trailing: isSelected
              ? Icon(
            Icons.check_circle,
            color: AppColors.blue,
            size: 20.sp,
          )
              : null,
          onTap: () {
            widget.onClientSelected(client.id, client.name);
            Navigator.pop(context);
          },
        );
      },
    );
  }
}
