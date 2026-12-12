import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import 'l10n/app_localizations.dart';
import 'models/app_grouping_settings.dart';
import 'models/cluster_settings.dart';
import 'pdf_editor_page.dart';
import 'services/android_incoming_pdf_service.dart';
import 'services/single_instance_service.dart';
import 'services/android_document_tree_service.dart';
import 'services/app_settings_service.dart';
import 'services/cache_service.dart';
import 'settings_page.dart';
import 'state/pdf_editor_controller.dart';
import 'state/theme_controller.dart';
import 'widgets/status_corner_card.dart';
import 'widgets/windows_window_controls.dart';

class PdfCropApp extends StatefulWidget {
  const PdfCropApp({
    required this.themeController,
    this.initialPdfPath,
    super.key,
  });

  final ThemeController themeController;
  final String? initialPdfPath;

  @override
  State<PdfCropApp> createState() => _PdfCropAppState();
}

class _PdfCropAppState extends State<PdfCropApp> {
  late final PdfEditorController _controller;
  late final AppSettingsService _appSettingsService;
  late final AndroidIncomingPdfService _incomingPdfService;
  late final SingleInstanceService _singleInstanceService;
  late final AndroidDocumentTreeService _androidDocumentTreeService;
  late final CacheService _cacheService;
  bool _draggingPdf = false;
  bool _handledInitialPdf = false;
  String? _statusMessage;
  AppGroupingSettings _groupingSettings = const AppGroupingSettings();
  bool _isBatchCropping = false;
  double? _batchProgress;
  String? _batchStatus;

  bool get _supportsHomeDropTarget =>
      defaultTargetPlatform != TargetPlatform.android &&
      defaultTargetPlatform != TargetPlatform.iOS;
  bool get _supportsBatchCrop =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  @override
  void initState() {
    super.initState();
    _controller = PdfEditorController();
    _appSettingsService = AppSettingsService();
    _incomingPdfService = AndroidIncomingPdfService();
    _singleInstanceService = SingleInstanceService();
    _androidDocumentTreeService = AndroidDocumentTreeService();
    _cacheService = CacheService();
    _controller.addListener(_onControllerChanged);
    _loadGroupingSettings();
    _bindIncomingPdfService();
    _bindSingleInstanceService();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _incomingPdfService.unbind();
    _singleInstanceService.unbind();
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadGroupingSettings() async {
    await _appSettingsService.init();
    final settings = _appSettingsService.loadGroupingSettings();
    if (!mounted) {
      return;
    }
    setState(() {
      _groupingSettings = settings;
    });
    await _maybeOpenInitialPdf();
  }

  Future<void> _maybeOpenInitialPdf() async {
    if (_handledInitialPdf) {
      return;
    }
    final path = widget.initialPdfPath;
    if (path == null || path.isEmpty) {
      return;
    }
    _handledInitialPdf = true;
    if (!_isPdfPath(path)) {
      _showMessage(context.l10n.notPdfInLaunchArgs(path));
      return;
    }
    if (!mounted) {
      return;
    }
    await _openPdfAndNavigate(path);
  }

  Future<void> _bindIncomingPdfService() async {
    try {
      await _incomingPdfService.bind(
        onIncomingPdf: _handleIncomingPdfPath,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context.l10n.externalPdfFailed(error.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const WindowsDragToMoveArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('ProCropper PDF'),
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: _openSettingsPage,
            icon: const Icon(Icons.settings_outlined),
          ),
          const WindowsWindowControls(),
        ],
      ),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: _supportsHomeDropTarget
                        ? DropTarget(
                            onDragEntered: (_) {
                              if (!_draggingPdf) {
                                setState(() => _draggingPdf = true);
                              }
                            },
                            onDragExited: (_) {
                              if (_draggingPdf) {
                                setState(() => _draggingPdf = false);
                              }
                            },
                            onDragDone: (detail) => _handleDropFiles(detail.files),
                            child: _buildHomeCard(context),
                          )
                        : _buildHomeCard(context),
                  ),
                ),
              );
            },
          ),
          if (_statusMessage != null)
            StatusCornerCard(
              title: l10n.tips,
              message: _statusMessage!,
              icon: Icon(
                Icons.info_outline_rounded,
                color: colorScheme.primary,
              ),
              bottom: _controller.isBusy ? 186 : 18,
              onClose: _dismissStatusMessage,
            ),
          if (_controller.isBusy)
            StatusCornerCard(
              title: l10n.processing,
              message: _controller.status ?? l10n.processingTask,
              bottom: _statusMessage != null ? 186 : 18,
            ),
          if (_isBatchCropping)
            StatusCornerCard(
              title: l10n.batching,
              message: _batchStatus ?? l10n.batchPreparing,
              progress: _batchProgress,
              bottom: _statusMessage != null
                  ? (_controller.isBusy ? 354 : 186)
                  : (_controller.isBusy ? 186 : 18),
            ),
        ],
      ),
    );
  }

  Widget _buildHomeCard(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.all(38),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              colorScheme.primary.withValues(alpha: _draggingPdf ? 0.24 : 0.16),
              colorScheme.surfaceContainerLow,
            ),
            colorScheme.surfaceContainerLowest,
          ],
        ),
        border: Border.all(
          color: _draggingPdf ? colorScheme.primary : colorScheme.outlineVariant,
          width: _draggingPdf ? 2.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: _draggingPdf ? 0.18 : 0.12),
            blurRadius: 36,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _draggingPdf ? Icons.file_download_done_rounded : Icons.picture_as_pdf_rounded,
              size: 54,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _draggingPdf ? l10n.releaseToImportPdf : l10n.appName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _draggingPdf
                ? l10n.dropPdfToOpen
                : (_supportsHomeDropTarget ? l10n.pickOrDropPdf : l10n.pickPdfOnly),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => _pickPdfAndOpenEditor(),
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(l10n.cropPdf),
          ),
          const SizedBox(height: 12),
          Tooltip(
            message: l10n.perPageCropTooltip,
            child: OutlinedButton.icon(
              onPressed: () => _pickPdfAndOpenEditor(perPage: true),
              icon: const Icon(Icons.filter_center_focus_rounded),
              label: Text(l10n.perPageCrop),
            ),
          ),
          if (_supportsBatchCrop) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isBatchCropping ? null : _runBatchCrop,
              icon: const Icon(Icons.auto_fix_high_rounded),
              label: Text(l10n.batchCrop),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickPdfAndOpenEditor({bool perPage = false}) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      final path = result?.files.single.path;
      if (path == null || !mounted) {
        return;
      }
      await _openPdfAndNavigate(path, perPage: perPage);
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context.l10n.openPdfFailedPrefix + error.toString());
    }
  }

  Future<void> _runBatchCrop() async {
    final l10n = context.l10n;
    if (!_supportsBatchCrop) {
      _showMessage(l10n.batchCropUnsupported);
      return;
    }

    final config = await _showBatchCropDialog();
    if (config == null || !mounted) {
      return;
    }

    if (Platform.isAndroid) {
      await _runAndroidBatchCrop(config);
      return;
    }

    final inputDirectory = config.inputPath;
    final outputDirectory = config.outputPath;
    if (inputDirectory.isEmpty || outputDirectory.isEmpty) {
      return;
    }

    setState(() {
      _isBatchCropping = true;
      _batchProgress = null;
      _batchStatus = l10n.batchPreparing;
      _statusMessage = null;
    });

    try {
      setState(() {
        _batchStatus = l10n.batchScanningDirectory(inputDirectory);
      });

      final normalizedInputDirectory = p.normalize(p.absolute(inputDirectory));
      final normalizedOutputDirectory = p.normalize(p.absolute(outputDirectory));
      final shouldExcludeOutputDirectory =
          normalizedInputDirectory != normalizedOutputDirectory &&
          _isPathInsideDirectory(
            normalizedOutputDirectory,
            normalizedInputDirectory,
          );
      final pdfFiles = Directory(inputDirectory)
          .listSync(
            recursive: config.settings.batchCropRecursive,
            followLinks: false,
          )
          .whereType<File>()
          .where(
            (file) =>
                !shouldExcludeOutputDirectory ||
                !_isPathInsideDirectory(
                  file.path,
                  normalizedOutputDirectory,
                ),
          )
          .where((file) => _isPdfPath(file.path))
          .toList()
        ..sort((a, b) => a.path.toLowerCase().compareTo(b.path.toLowerCase()));

      if (pdfFiles.isEmpty) {
        _showMessage(l10n.batchNoPdfFound(inputDirectory));
        return;
      }

      var successCount = 0;
      final failures = <String>[];

      for (var index = 0; index < pdfFiles.length; index++) {
        final file = pdfFiles[index];
        final fileName = file.uri.pathSegments.isNotEmpty
            ? file.uri.pathSegments.last
            : file.path.split(RegExp(r'[\\/]')).last;

        if (!mounted) {
          return;
        }

        setState(() {
          _batchProgress = index / pdfFiles.length;
          _batchStatus = l10n.batchProcessingFile(
            index + 1,
            pdfFiles.length,
            fileName,
          );
        });

        final batchController = PdfEditorController();
        try {
          await batchController.openFile(
            file.path,
            initialSettings: ClusterSettings(
              smartGroupingLevel: config.settings.defaultSmartGroupingLevel,
              separateOddEven: config.settings.defaultSeparateOddEven,
            ),
            passwordProvider: _buildPasswordProvider(
              file.path,
              dialogTitle: l10n.batchPasswordPromptTitle(fileName),
            ),
          );
          final outputPath = _buildBatchOutputPath(
            inputDirectory: normalizedInputDirectory,
            sourcePath: file.path,
            outputDirectory: normalizedOutputDirectory,
            settings: config.settings,
          );
          await Directory(p.dirname(outputPath)).create(recursive: true);
          await batchController.export(destinationPath: outputPath);
          successCount++;
        } catch (error) {
          failures.add('$fileName: ${_normalizeBatchFailure(error)}');
        } finally {
          await batchController.disposeProject();
          batchController.dispose();
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _batchProgress = 1;
        _batchStatus = l10n.batchCompleted(
          successCount,
          failures.length,
        );
      });

      if (failures.isEmpty) {
        _showMessage(l10n.batchCompleted(successCount, 0));
      } else {
        _showMessage(
          l10n.batchPartialFailureSummary(
            successCount,
            failures.length,
            failures.take(5).join('\n'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(l10n.batchFailedWithDetails(error.toString()));
    } finally {
      if (mounted) {
        setState(() {
          _isBatchCropping = false;
        });
      }
    }
  }

  Future<void> _runAndroidBatchCrop(_BatchCropConfig config) async {
    final l10n = context.l10n;
    final inputTreeUri = config.inputPath;
    final outputTreeUri = config.outputPath;
    if (inputTreeUri.isEmpty || outputTreeUri.isEmpty) {
      return;
    }

    setState(() {
      _isBatchCropping = true;
      _batchProgress = null;
      _batchStatus = l10n.batchPreparing;
      _statusMessage = null;
    });

    try {
      setState(() {
        _batchStatus = l10n.batchScanningDirectory(l10n.selectBatchInputDirectory);
      });

      final pdfFiles = await _androidDocumentTreeService.listPdfFilesInTree(
        treeUri: inputTreeUri,
        recursive: config.settings.batchCropRecursive,
      );

      if (pdfFiles.isEmpty) {
        _showMessage(l10n.batchNoPdfFound(l10n.selectBatchInputDirectory));
        return;
      }

      final sortedFiles = [...pdfFiles]
        ..sort((a, b) {
          final aPath = '${a.relativeDirectory}/${a.fileName}'.toLowerCase();
          final bPath = '${b.relativeDirectory}/${b.fileName}'.toLowerCase();
          return aPath.compareTo(bPath);
        });

      var successCount = 0;
      final failures = <String>[];

      for (var index = 0; index < sortedFiles.length; index++) {
        final file = sortedFiles[index];
        if (!mounted) {
          return;
        }

        setState(() {
          _batchProgress = index / sortedFiles.length;
          _batchStatus = l10n.batchProcessingFile(
            index + 1,
            sortedFiles.length,
            file.fileName,
          );
        });

        final cachedInputPath = await _androidDocumentTreeService.copyTreeFileToCache(
          documentUri: file.uri,
          fileName: file.fileName,
        );
        if (cachedInputPath == null || cachedInputPath.isEmpty) {
          failures.add('${file.fileName}: ${l10n.batchFailedToReadSourceFile}');
          continue;
        }

        final batchController = PdfEditorController();
        String? temporaryExportPath;
        try {
          await batchController.openFile(
            cachedInputPath,
            initialSettings: ClusterSettings(
              smartGroupingLevel: config.settings.defaultSmartGroupingLevel,
              separateOddEven: config.settings.defaultSeparateOddEven,
            ),
            passwordProvider: _buildPasswordProvider(
              cachedInputPath,
              dialogTitle: l10n.batchPasswordPromptTitle(file.fileName),
            ),
          );
          temporaryExportPath = await batchController.createTemporaryExportPath();
          if (temporaryExportPath == null || temporaryExportPath.isEmpty) {
            throw StateError('Failed to create temporary export path.');
          }
          await batchController.export(destinationPath: temporaryExportPath);
          await _androidDocumentTreeService.writeFileToTree(
            treeUri: outputTreeUri,
            relativeDirectory: file.relativeDirectory,
            fileName: _suggestedOutputFileName(
              file.fileName,
              settings: config.settings,
            ),
            sourcePath: temporaryExportPath,
          );
          successCount++;
        } catch (error) {
          failures.add('${file.fileName}: ${_normalizeBatchFailure(error)}');
        } finally {
          if (temporaryExportPath != null) {
            try {
              await batchController.deleteTemporaryExport(temporaryExportPath);
            } catch (_) {
              // Ignore per-file temp export cleanup failure.
            }
          }
          try {
            final cachedInputFile = File(cachedInputPath);
            if (await cachedInputFile.exists()) {
              await cachedInputFile.delete();
            }
          } catch (_) {
            // Ignore per-file input cache cleanup failure.
          }
          await batchController.disposeProject();
          batchController.dispose();
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _batchProgress = 1;
        _batchStatus = l10n.batchCompleted(
          successCount,
          failures.length,
        );
      });

      if (failures.isEmpty) {
        _showMessage(l10n.batchCompleted(successCount, 0));
      } else {
        _showMessage(
          l10n.batchPartialFailureSummary(
            successCount,
            failures.length,
            failures.take(5).join('\n'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(l10n.batchFailedWithDetails(error.toString()));
    } finally {
      if (mounted) {
        setState(() {
          _isBatchCropping = false;
        });
      }
      await _clearExportCacheSilently();
    }
  }

  Future<_BatchCropConfig?> _showBatchCropDialog() async {
    final inputController = TextEditingController();
    final outputController = TextEditingController();
    var settings = _groupingSettings;

    final result = await showDialog<_BatchCropConfig>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final l10n = context.l10n;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickInputDirectory() async {
              final selectedPath = await _pickBatchDirectory(
                title: l10n.selectBatchInputDirectory,
              );
              if (selectedPath == null || selectedPath.isEmpty) {
                return;
              }
              inputController.text = selectedPath;
              setDialogState(() {});
            }

            Future<void> pickOutputDirectory() async {
              final selectedPath = await _pickBatchDirectory(
                title: l10n.selectBatchOutputDirectory,
              );
              if (selectedPath == null || selectedPath.isEmpty) {
                return;
              }
              outputController.text = selectedPath;
              setDialogState(() {});
            }

            final canStart =
                inputController.text.trim().isNotEmpty &&
                outputController.text.trim().isNotEmpty;

            return AlertDialog(
              title: Text(l10n.batchCropDialogTitle),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.batchCropDialogDescription),
                      const SizedBox(height: 20),
                      Text(
                        l10n.batchCropPathSection,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      _buildBatchPathTile(
                        context: context,
                        title: l10n.selectBatchInputDirectory,
                        value: inputController.text,
                        onPressed: pickInputDirectory,
                      ),
                      const SizedBox(height: 12),
                      _buildBatchPathTile(
                        context: context,
                        title: l10n.selectBatchOutputDirectory,
                        value: outputController.text,
                        onPressed: pickOutputDirectory,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.batchCropOptionsSection,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SmartGroupingLevel.values.map((level) {
                          return ChoiceChip(
                            label: Text(_smartGroupingLevelLabel(level)),
                            selected:
                                settings.defaultSmartGroupingLevel == level,
                            onSelected: (_) {
                              settings = settings.copyWith(
                                defaultSmartGroupingLevel: level,
                              );
                              setDialogState(() {});
                            },
                          );
                        }).toList(growable: false),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.defaultSeparateOddEven,
                        title: Text(l10n.defaultSeparateOddEvenForNewPdf),
                        subtitle: Text(
                          l10n.defaultSeparateOddEvenForNewPdfDescription,
                        ),
                        onChanged: (value) {
                          settings = settings.copyWith(
                            defaultSeparateOddEven: value,
                          );
                          setDialogState(() {});
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.batchCropRecursive,
                        title: Text(l10n.batchCropRecursive),
                        subtitle: Text(l10n.batchCropRecursiveDescription),
                        onChanged: (value) {
                          settings = settings.copyWith(
                            batchCropRecursive: value,
                          );
                          setDialogState(() {});
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.useOriginalFileNameForExport,
                        title: Text(l10n.useOriginalFileNameForExport),
                        subtitle: Text(
                          l10n.useOriginalFileNameForExportDescription,
                        ),
                        onChanged: (value) {
                          settings = settings.copyWith(
                            useOriginalFileNameForExport: value,
                          );
                          setDialogState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: canStart
                      ? () {
                          Navigator.of(context).pop(
                            _BatchCropConfig(
                              inputPath: inputController.text.trim(),
                              outputPath: outputController.text.trim(),
                              settings: settings,
                            ),
                          );
                        }
                      : null,
                  child: Text(l10n.startBatchCrop),
                ),
              ],
            );
          },
        );
      },
    );

    inputController.dispose();
    outputController.dispose();
    return result;
  }

  Widget _buildBatchPathTile({
    required BuildContext context,
    required String title,
    required String value,
    required VoidCallback onPressed,
  }) {
    final l10n = context.l10n;
    final hasValue = value.trim().isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  hasValue ? value : l10n.batchPathNotSelected,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: hasValue
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: onPressed,
            child: Text(hasValue ? l10n.changeFolder : l10n.chooseFolder),
          ),
        ],
      ),
    );
  }

  Future<String?> _pickBatchDirectory({required String title}) async {
    if (Platform.isAndroid) {
      return _androidDocumentTreeService.pickDirectoryTree();
    }
    return _pickDirectory(title: title);
  }

  String _smartGroupingLevelLabel(SmartGroupingLevel level) {
    final l10n = L10n.current;
    switch (level) {
      case SmartGroupingLevel.basic:
        return l10n.groupingLevelBasic;
      case SmartGroupingLevel.balanced:
        return l10n.groupingLevelBalanced;
      case SmartGroupingLevel.strict:
        return l10n.groupingLevelStrict;
    }
  }

  Future<void> _handleDropFiles(List<dynamic> files) async {
    if (!_supportsHomeDropTarget) {
      return;
    }
    if (_draggingPdf && mounted) {
      setState(() => _draggingPdf = false);
    }
    final dynamic droppedPdf = files.cast<dynamic>().firstWhere(
          (file) => file != null && _isPdfPath(file.path as String),
          orElse: () => null,
        );
    final path = droppedPdf?.path as String?;
    if (path == null) {
      if (!mounted) {
        return;
      }
      _showMessage(context.l10n.pleaseDropPdf);
      return;
    }
    await _openPdfAndNavigate(path);
  }

  Future<void> _openPdfAndNavigate(String path, {bool perPage = false}) async {
    final passwordProvider = _buildPasswordProvider(path);
    await _controller.openFile(
      path,
      initialSettings: ClusterSettings(
        smartGroupingLevel: _groupingSettings.defaultSmartGroupingLevel,
        separateOddEven: _groupingSettings.defaultSeparateOddEven,
        perPage: perPage,
      ),
      passwordProvider: passwordProvider,
    );
    if (!mounted || _controller.project == null) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PdfEditorPage(
          controller: _controller,
        ),
      ),
    );
    await _clearExportCacheSilently();
  }

  Future<void> _bindSingleInstanceService() async {
    try {
      await _singleInstanceService.bind(
        onArguments: _handleForwardedArguments,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context.l10n.externalPdfFailed(error.toString()));
    }
  }

  /// Arguments from a second launch of the app (e.g. a PDF opened from the
  /// file manager while the app is already running).
  Future<void> _handleForwardedArguments(List<String> arguments) async {
    final pdfPath = arguments.cast<String?>().firstWhere(
          (argument) => argument != null && _isPdfPath(argument),
          orElse: () => null,
        );
    if (pdfPath != null) {
      await _handleIncomingPdfPath(pdfPath);
      return;
    }
    if (mounted) {
      _showMessage(context.l10n.notPdfInLaunchArgs(arguments.first));
    }
  }

  Future<void> _handleIncomingPdfPath(String path) async {
    if (!mounted) {
      return;
    }
    try {
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (!mounted) {
        return;
      }
      await _openPdfAndNavigate(path);
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(context.l10n.externalPdfOpenFailed(error.toString()));
    }
  }

  bool _isPdfPath(String path) => path.toLowerCase().endsWith('.pdf');

  String _buildBatchOutputPath({
    required String inputDirectory,
    required String sourcePath,
    required String outputDirectory,
    required AppGroupingSettings settings,
  }) {
    final normalizedSourcePath = p.normalize(p.absolute(sourcePath));
    final relativeSourcePath = p.relative(
      normalizedSourcePath,
      from: inputDirectory,
    );
    final sourceDirectory = p.dirname(relativeSourcePath);
    final sourceFileName = p.basename(relativeSourcePath);
    final outputFileName = _suggestedOutputFileName(
      sourceFileName,
      settings: settings,
    );
    return sourceDirectory == '.' || sourceDirectory.isEmpty
        ? p.join(outputDirectory, outputFileName)
        : p.join(outputDirectory, sourceDirectory, outputFileName);
  }

  Future<String?> _pickDirectory({required String title}) async {
    if (Platform.isMacOS) {
      final result = await FilePicker.pickFileAndDirectoryPaths(
        type: FileType.any,
      );
      if (result == null || result.isEmpty) {
        return null;
      }
      final selectedPath = result.first;
      final entityType = FileSystemEntity.typeSync(selectedPath);
      if (entityType == FileSystemEntityType.directory) {
        return selectedPath;
      }
      return p.dirname(selectedPath);
    }
    return FilePicker.getDirectoryPath(dialogTitle: title);
  }

  bool _isPathInsideDirectory(String targetPath, String directoryPath) {
    final normalizedTargetPath = p.normalize(p.absolute(targetPath));
    final normalizedDirectoryPath = p.normalize(p.absolute(directoryPath));
    return normalizedTargetPath == normalizedDirectoryPath ||
        p.isWithin(normalizedDirectoryPath, normalizedTargetPath);
  }

  String _suggestedOutputFileName(
    String fileName, {
    AppGroupingSettings? settings,
  }) {
    final effectiveSettings = settings ?? _groupingSettings;
    if (effectiveSettings.useOriginalFileNameForExport) {
      return fileName;
    }
    final baseName = fileName.toLowerCase().endsWith('.pdf')
        ? fileName.substring(0, fileName.length - 4)
        : fileName;
    return L10n.current.croppedFileName(baseName);
  }

  PdfPasswordProvider _buildPasswordProvider(
    String path, {
    String? dialogTitle,
  }) {
    var attemptCount = 0;
    return () async {
      if (!mounted) {
        return null;
      }
      if (attemptCount == 0) {
        attemptCount++;
        return '';
      }
      final password = await _promptPdfPassword(
        path,
        dialogTitle: dialogTitle,
        wrongPassword: attemptCount > 1,
      );
      if (password != null) {
        attemptCount++;
      }
      return password;
    };
  }

  Future<String?> _promptPdfPassword(
    String path, {
    String? dialogTitle,
    bool wrongPassword = false,
  }) async {
    final passwordController = TextEditingController();
    final fileName = p.basename(path);
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(dialogTitle ?? l10n.passwordProtectedPdf),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.passwordRequiredForPdf(fileName)),
              if (wrongPassword) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.wrongPdfPassword,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: passwordController,
                autofocus: true,
                obscureText: true,
                onSubmitted: (value) =>
                    Navigator.of(context).pop(value.trim().isEmpty ? null : value),
                decoration: InputDecoration(
                  labelText: l10n.pdfPassword,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final value = passwordController.text.trim();
                Navigator.of(context).pop(value.isEmpty ? null : value);
              },
              child: Text(l10n.open),
            ),
          ],
        );
      },
    );
    passwordController.dispose();
    return password;
  }

  String _normalizeBatchFailure(Object error) {
    if (error is PdfPasswordException) {
      return context.l10n.batchPasswordSkipped;
    }
    return error.toString();
  }

  Future<void> _openSettingsPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsPage(
          themeController: widget.themeController,
        ),
      ),
    );
    await _loadGroupingSettings();
  }

  Future<void> _clearExportCacheSilently() async {
    try {
      await _cacheService.clearTemporaryFiles();
    } catch (_) {
      // Ignore cache cleanup failures when returning to the home page.
    }
  }

  void _showMessage(String message) {
    setState(() {
      _statusMessage = message;
    });
  }

  void _dismissStatusMessage() {
    if (_statusMessage == null) {
      return;
    }
    setState(() {
      _statusMessage = null;
    });
  }
}

class _BatchCropConfig {
  const _BatchCropConfig({
    required this.inputPath,
    required this.outputPath,
    required this.settings,
  });

  final String inputPath;
  final String outputPath;
  final AppGroupingSettings settings;
}
