import 'package:flutter/material.dart';

import '../../widgets/agromate_button.dart';
import 'agrosmart_system_info_view_model.dart';
import 'widgets/system_info_card.dart';
import 'widgets/system_info_row.dart';

class AgrosmartSystemInfoView extends StatelessWidget {
  final String macAddress;

  const AgrosmartSystemInfoView({super.key, required this.macAddress});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: AgrosmartSystemInfoViewModel.getInstance(context, macAddress),
      builder: (context, snapshot) {
        final viewModel = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting ||
            viewModel == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              'System Info',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A5F),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SystemInfoCard(
                  icon: Icons.memory,
                  title: 'Firmware',
                  children: [
                    SystemInfoRow(
                      label: 'Firmware Hash',
                      value: viewModel.firmwareHash,
                    ),
                    SystemInfoRow(
                      label: 'IDF Version',
                      value: viewModel.idfVersion,
                    ),
                    SystemInfoRow(
                      label: 'Compile Date',
                      value: viewModel.compileDate,
                    ),
                    SystemInfoRow(
                      label: 'Compile Time',
                      value: viewModel.compileTime,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SystemInfoCard(
                  icon: Icons.developer_board,
                  title: 'Hardware',
                  children: [
                    SystemInfoRow(
                      label: 'CPU Frequency',
                      value: viewModel.cpuFrequency,
                    ),
                    SystemInfoRow(
                      label: 'Free Heap',
                      value: viewModel.freeHeap,
                    ),
                    SystemInfoRow(
                      label: 'Free Internal Heap',
                      value: viewModel.freeInternalHeap,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SystemInfoCard(
                  icon: Icons.wifi,
                  title: 'WiFi',
                  children: [
                    SystemInfoRow(label: 'SSID', value: viewModel.wifiSsid),
                    SystemInfoRow(label: 'IP Address', value: viewModel.wifiIp),
                    SystemInfoRow(label: 'RSSI', value: viewModel.wifiRssi),
                  ],
                ),
                const SizedBox(height: 16),
                SystemInfoCard(
                  icon: Icons.security,
                  title: 'Security',
                  children: [
                    SystemInfoRow(
                      label: 'Flash Encryption',
                      value: viewModel.flashEncryptionText,
                      valueColor: viewModel.flashEncryption
                          ? Colors.green
                          : Colors.red,
                    ),
                    SystemInfoRow(
                      label: 'Secure Boot',
                      value: viewModel.secureBootText,
                      valueColor: viewModel.secureBoot
                          ? Colors.green
                          : Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: AgromateButton(
                    text: "Update",
                    icon: Icons.system_update,
                    onPressed: () => viewModel.updateAgrosmart(context),
                    color: const Color(0xFFF39C12),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: AgromateButton(
                    text: "Reboot",
                    icon: Icons.restart_alt,
                    onPressed: () => viewModel.rebootAgrosmart(context),
                    color: const Color(0xFFE67E22),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
