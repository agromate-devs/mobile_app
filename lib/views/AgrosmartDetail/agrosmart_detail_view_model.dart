import 'package:agromate/models/agrosmart_metrics.dart';
import 'package:agromate/models/app_caches.dart';
import 'package:agromate/models/owned_agrosmart.dart';
import 'package:agromate/views/AgrosmartDetail/agrosmart_detail_repository.dart';
import 'package:agromate/views/SystemInfo/agrosmart_system_info_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../utils.dart';
import '../MainUI/main_ui.dart';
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

  /// Goes back to the Home, rebuilding it if the alias changed so the new
  /// alias is shown, otherwise simply pops the page
  void goBack(BuildContext context) {
    if (aliasChanged) {
      // Don't use const since we need homepage to get rebuild
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => MainUI()));
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<List<AgrosmartMetric>> loadMetricsHistory() async {
    final data = await _repository.getAgrosmartMetrics(_model.macAddress);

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
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
      onProceed: () async {
        // The dialog is already closed here, so re-check the value before sending it
        final error = durationValidator("$_actionDuration");
        if (error != null) {
          showAlert(context, title: "Invalid value", message: error);
          return;
        }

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
      ); // Invalidate the cache to be sure that backend work fine(in case of error the agrosmart doesn't get removed but user can still see it)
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
            onProceed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => MainUI()));
            },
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
    await showCustomAlert(
      context,
      title: "Change Alias",
      content: Form(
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
      onProceed: () async {
        if (_model.alias.isEmpty || _model.alias.length > 10) {
          await showAlert(
            context,
            title: "Invalid Alias",
            message:
                "Invalid alias. Please enter a non-empty alias up to 10 characters long.",
          );
          return;
        }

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
