import 'package:agromate/models/agrosmart_metrics.dart';
import 'package:agromate/models/app_caches.dart';
import 'package:agromate/models/owned_agrosmart.dart';
import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/views/AgrosmartDetail/agrosmart_detail_repository.dart';
import 'package:agromate/views/SystemInfo/agrosmart_system_info_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../utils.dart';
import '../PlantCareSettings/plant_care_settings_view.dart';
import 'agrosmart_detail_model.dart';

class AgrosmartDetailViewModel {
  final AgrosmartDetailModel _model;
  final AgrosmartDetailRepository _repository = AgrosmartDetailRepository();

  AgrosmartDetailViewModel({required OwnedAgrosmart agrosmart})
    : _model = AgrosmartDetailModel(agrosmart: agrosmart);

  bool get aliasChanged => _model.aliasChanged;

  String get macAddress => _model.macAddress;

  String get plantName => _model.plant.name;

  String get plantImage => _model.plant.image;

  /// Goes back to the Home. The result is true if the agrosmarts list changed
  /// (here the alias), so the Home reloads it only when needed
  void goBack(BuildContext context) {
    Navigator.of(context).pop(aliasChanged);
  }

  Future<List<AgrosmartMetric>> loadMetricsHistory(BuildContext context) async {
    // The charts are hidden, but this runs when the page is built
    if (!hasPermission(Permission.agrosmartMetricsRead)) return [];

    final List<dynamic>? data;
    try {
      data = await _repository.getAgrosmartMetrics(_model.macAddress);
    } on AgrosmartNotOwnedException {
      // The Home reloads the list when this page is closed
      _metricsCache.remove(_model.macAddress);
      _agrosmartsCache.invalidate(agrosmartsCacheKey);
      // The HTTP client already showed agrosmartNotOwnedMessage and returns only
      // after it's closed, so this pops the page and not the alert
      if (context.mounted) Navigator.of(context).pop(true);
      return [];
    }

    if (data == null) {
      return [];
    }

    final metrics = data
        .whereType<Map<String, dynamic>>()
        .map(AgrosmartMetric.fromAvgJson)
        .toList();

    metrics.sort((a, b) => b.time.compareTo(a.time));
    return metrics;
  }

  int _actionDuration = 1;

  void controlAgrosmart(bool hydrate, BuildContext context) {
    const int minHydrationMl = 50;
    const int minHumidificationMinutes = 1;
    final action = hydrate ? "Hydration" : "Humidification";
    final minValue = hydrate ? minHydrationMl : minHumidificationMinutes;
    final unit = hydrate ? "ml" : "minute";
    final formKey = GlobalKey<FormState>();
    _actionDuration = minValue;

    String? durationValidator(String? value) {
      final parsed = int.tryParse(value?.trim() ?? "");
      if (parsed == null) {
        return "Please enter a valid number";
      }
      if (parsed < minValue) {
        return "Can't be less than $minValue $unit";
      }
      return null;
    }

    showCustomAlert(
      context,
      title: "Start $action",
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hydrate
                  ? "How many ml do you want to hydrate? Can't be less than $minValue ml"
                  : "How many minutes do you want to humidify? Can't be less than $minValue minute",
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: "$_actionDuration",
              decoration: InputDecoration(
                labelText: hydrate ? "Water (ml)" : "Duration (minutes)",
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                _actionDuration = int.tryParse(value.trim()) ?? 0;
              },
              validator: durationValidator,
            ),
          ],
        ),
      ),
      confirmText: "Start",
      cancelText: "Cancel",
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () async {
        if (durationValidator("$_actionDuration") != null) return;

        bool success;

        if (hydrate) {
          success = await _repository.startHydration(
            _model.macAddress,
            _actionDuration,
          );
        } else {
          success = await _repository.startHumidification(
            _model.macAddress,
            _actionDuration,
          );
        }
        if (!context.mounted) return;

        if (success) {
          showAlert(
            context,
            onProceed: () {
              Navigator.of(context).pop();
            },
            title: "$action Started",
            message: "$action started successfully!",
          );
        } else {
          showAlert(
            context,
            title: "$action Failed",
            message:
                "Failed to start ${action.toLowerCase()}. Please try again.",
          );
        }
      },
      onCancel: () {
        _actionDuration = 1; // Reset to default if cancelled
      },
    );
  }

  final _metricsCache = GetIt.instance<AgrosmartMetricsCache>();
  final _agrosmartsCache = GetIt.instance<AgrosmartsCache>();

  Future<void> deleteAgrosmart(BuildContext context) async {
    void removeFromCache() {
      _metricsCache.remove(_model.macAddress);
      _agrosmartsCache.invalidate(
        agrosmartsCacheKey,
      ); // Invalidate the cache to be sure that backend works fine(in case of error the agrosmart doesn't get removed but user can still see it)
    }

    // Show confirmation dialog
    await showAlert(
      context,
      title: "Agrosmart deletion",
      message: "Are you sure to delete this Agrosmart?",
      confirmText: "Yes",
      cancelText: "No",
      onProceed: () async {
        final success = await _repository.deleteAgrosmart(_model.macAddress);
        if (success) {
          removeFromCache();
        }
        if (!context.mounted) return;
        if (success) {
          await showAlert(
            context,
            title: "Agrosmart deletion",
            message: "Agrosmart deleted successfully!",
            // The agrosmarts list changed: the Home reloads it
            onProceed: () => Navigator.of(context).pop(true),
          );
        } else {
          await showAlert(
            context,
            title: "Agrosmart deletion",
            message: "Failed to delete Agrosmart.",
          );
        }
      },
      onCancel: () {},
    );
  }

  Future<void> modifyAgrosmart(BuildContext context) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlantCareSettingsView(
          plant: _model.plant,
          macAddress: _model.macAddress,
          espPassword: "", // No need for password when modifying
          username: getUsername(context),
        ),
      ),
    );
  }

  Future<void> changeAlias(BuildContext context) async {
    final formKey = GlobalKey<FormState>();

    await showCustomAlert(
      context,
      title: "Change Alias",
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: TextFormField(
          decoration: const InputDecoration(
            labelText: 'New alias',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.name,
          onChanged: _model.setAlias,
          validator: (value) {
            var result = isValidStringValidator(value);
            if (result != null) {
              return result;
            }
            if (value!.length > 10) {
              return "Alias cannot be longer than 10 characters";
            }
            return null;
          },
        ),
      ),
      confirmText: "Change",
      cancelText: "Cancel",
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () async {
        if (_model.alias.isEmpty || _model.alias.length > 10) return;

        final success = await _repository.changeAlias(
          _model.macAddress,
          _model.alias,
        );

        if (!context.mounted) return;

        if (success) {
          // Force refresh of agrosmarts list in Home
          _agrosmartsCache.invalidate(agrosmartsCacheKey);
          _model.setAliasChanged(true);
          await showAlert(
            context,
            title: "Alias Changed",
            message: "Alias changed successfully to '${_model.alias}'!",
            onProceed: () {},
          );
        } else {
          await showAlert(
            context,
            title: "Change Failed",
            message: "Failed to change alias. Please try again.",
          );
        }
      },
    );
  }

  Future<void> showSystemInfo(BuildContext context) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AgrosmartSystemInfoView(macAddress: _model.macAddress),
      ),
    );
  }
}
