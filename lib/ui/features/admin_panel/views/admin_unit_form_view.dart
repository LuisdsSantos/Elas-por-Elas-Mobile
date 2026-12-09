import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/models/tipo_servico_model.dart';
import '../../../../data/models/unidade_apoio_model.dart';
import '../../../../data/repositories/admin_units_repository.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/status_banner.dart';
import '../../auth/auth_validators.dart';
import '../widgets/admin_map_picker.dart';

typedef AdminUnitSubmitHandler = Future<String?> Function(
  AdminUnitPayload payload,
);

/// Formulário administrativo de criação e edição de pontos de apoio
/// (`US-09.3` e `US-09.4`), com paridade total com `html/admin.html`.
class AdminUnitFormView extends StatefulWidget {
  const AdminUnitFormView({
    super.key,
    required this.serviceTypes,
    required this.onSubmit,
    this.initialUnit,
  });

  final List<TipoServicoModel> serviceTypes;
  final AdminUnitSubmitHandler onSubmit;
  final UnidadeApoioModel? initialUnit;

  @override
  State<AdminUnitFormView> createState() => _AdminUnitFormViewState();
}

class _AdminUnitFormViewState extends State<AdminUnitFormView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _hoursController;
  late final TextEditingController _descController;
  late final TextEditingController _cityController;
  late final TextEditingController _bairroController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _siteController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  String? _selectedCategory;
  late Set<String> _selectedModes;
  late Set<String> _selectedServiceIds;
  LatLng? _selectedPoint;

  String? _coordsError;
  String? _submitError;
  bool _isSubmitting = false;

  bool get _isEditing => widget.initialUnit != null;

  @override
  void initState() {
    super.initState();
    final UnidadeApoioModel? u = widget.initialUnit;
    _nameController = TextEditingController(text: u?.nome ?? '');
    _hoursController =
        TextEditingController(text: u?.horarioFuncionamento ?? '');
    _descController = TextEditingController(text: u?.descricao ?? '');
    _cityController = TextEditingController(text: u?.cidade ?? '');
    _bairroController = TextEditingController(text: u?.bairro ?? '');
    _addressController = TextEditingController(text: u?.endereco ?? '');
    _phoneController = TextEditingController(text: u?.telefone ?? '');
    _siteController = TextEditingController(text: u?.site ?? '');

    _selectedCategory = u?.resolvedCategory;
    _selectedModes = u != null
        ? u.modalidades.toSet()
        : <String>{'PRESENCIAL', 'TELEFONE'};
    _selectedServiceIds =
        u != null ? u.servicos.map((s) => s.id).toSet() : <String>{};

    if (u != null && u.hasCoordinates) {
      _selectedPoint = LatLng(u.latitude!, u.longitude!);
      _latController =
          TextEditingController(text: u.latitude!.toStringAsFixed(6));
      _lngController =
          TextEditingController(text: u.longitude!.toStringAsFixed(6));
    } else {
      _latController = TextEditingController();
      _lngController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hoursController.dispose();
    _descController.dispose();
    _cityController.dispose();
    _bairroController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _siteController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _onMapPointSelected(LatLng? point) {
    setState(() {
      _selectedPoint = point;
      _coordsError = null;
      if (point != null) {
        _latController.text = point.latitude.toStringAsFixed(6);
        _lngController.text = point.longitude.toStringAsFixed(6);
      } else {
        _latController.clear();
        _lngController.clear();
      }
    });
  }

  void _syncMapFromTextFields() {
    final String latRaw = _latController.text.trim().replaceAll(',', '.');
    final String lngRaw = _lngController.text.trim().replaceAll(',', '.');
    if (latRaw.isEmpty || lngRaw.isEmpty) return;

    final double? lat = double.tryParse(latRaw);
    final double? lng = double.tryParse(lngRaw);
    if (lat != null &&
        lng != null &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180) {
      setState(() {
        _selectedPoint = LatLng(lat, lng);
        _coordsError = null;
      });
    }
  }

  bool _validateCoordinates() {
    final String latRaw = _latController.text.trim().replaceAll(',', '.');
    final String lngRaw = _lngController.text.trim().replaceAll(',', '.');

    if (latRaw.isEmpty && lngRaw.isEmpty) {
      setState(() => _coordsError = null);
      return true;
    }

    if (latRaw.isEmpty || lngRaw.isEmpty) {
      setState(() {
        _coordsError =
            'Informe tanto a latitude quanto a longitude, ou deixe ambas vazias.';
      });
      return false;
    }

    final double? lat = double.tryParse(latRaw);
    final double? lng = double.tryParse(lngRaw);
    if (lat == null ||
        lng == null ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      setState(() {
        _coordsError =
            'Coordenadas inválidas. Latitude deve estar entre -90 e 90 e longitude entre -180 e 180.';
      });
      return false;
    }

    setState(() => _coordsError = null);
    return true;
  }

  String? _nullIfBlank(TextEditingController controller) {
    final String v = controller.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _submit() async {
    final bool formOk = _formKey.currentState!.validate();
    final bool coordsOk = _validateCoordinates();
    if (!formOk || !coordsOk) return;

    final String latRaw = _latController.text.trim().replaceAll(',', '.');
    final String lngRaw = _lngController.text.trim().replaceAll(',', '.');

    final AdminUnitPayload payload = AdminUnitPayload(
      nome: _nameController.text.trim(),
      descricao: _nullIfBlank(_descController),
      cidade: _cityController.text.trim(),
      bairro: _nullIfBlank(_bairroController),
      endereco: _nullIfBlank(_addressController),
      telefone: _nullIfBlank(_phoneController),
      site: _nullIfBlank(_siteController),
      tipoServicoIds: _selectedServiceIds.toList(),
      categoria: _selectedCategory,
      horarioFuncionamento: _nullIfBlank(_hoursController),
      modalidades: _selectedModes.toList(),
      latitude: latRaw.isEmpty ? null : double.parse(latRaw),
      longitude: lngRaw.isEmpty ? null : double.parse(lngRaw),
    );

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final String? error = await widget.onSubmit(payload);
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _submitError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> citySuggestions =
        SupportCatalog.bairrosPorMunicipio.keys.toList()..sort();
    final List<String> bairroSuggestions =
        SupportCatalog.bairrosPorMunicipio[_cityController.text.trim()] ??
            const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar ponto de apoio' : 'Cadastrar ponto de apoio',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            // 1. Identificação
            Text('Identificação', style: text.titleMedium),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('admin_unit_name'),
              controller: _nameController,
              maxLength: 255,
              decoration: const InputDecoration(
                labelText: 'Nome do ponto de apoio *',
                hintText: 'Ex.: Centro de Referência da Mulher',
              ),
              validator: (String? v) {
                if (v == null || v.trim().length < 3) {
                  return 'Informe o nome do ponto de apoio.';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('admin_unit_category'),
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Categoria no mapa *',
              ),
              hint: const Text('Selecione'),
              items: SupportCatalog.categoriasPosto.entries
                  .map<DropdownMenuItem<String>>(
                    (MapEntry<String, String> e) => DropdownMenuItem<String>(
                      value: e.key,
                      child: Text(e.value),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) =>
                  setState(() => _selectedCategory = value),
              validator: (String? value) =>
                  value == null ? 'Escolha uma categoria.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('admin_unit_hours'),
              controller: _hoursController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Horário de funcionamento',
                hintText: 'Ex.: Seg a sex, 8h às 17h ou 24 horas',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                hintText:
                    'Descreva brevemente o acolhimento e os serviços oferecidos.',
              ),
            ),
            const SizedBox(height: 20),

            // 2. Endereço e contato
            Text('Endereço e contato', style: text.titleMedium),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('admin_unit_city'),
              controller: _cityController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Município *',
                hintText: 'Ex.: Recife',
              ),
              onChanged: (_) => setState(() {}),
              validator: (String? v) => AuthValidators.requiredText(
                v,
                message: 'Informe o município.',
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: citySuggestions
                  .map<Widget>(
                    (String city) => ActionChip(
                      label: Text(city),
                      onPressed: () {
                        setState(() => _cityController.text = city);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bairroController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Bairro',
                hintText: 'Ex.: Boa Vista',
              ),
            ),
            if (bairroSuggestions.isNotEmpty) ...<Widget>[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: bairroSuggestions
                    .take(6)
                    .map<Widget>(
                      (String b) => ActionChip(
                        label: Text(b),
                        onPressed: () =>
                            setState(() => _bairroController.text = b),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
            ],
            TextFormField(
              controller: _addressController,
              maxLength: 255,
              decoration: const InputDecoration(
                labelText: 'Endereço completo',
                hintText: 'Ex.: Rua Bernardo Guimarães, 470',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: <TextInputFormatter>[BrPhoneInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Telefone',
                hintText: '(81) 3000-0000',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _siteController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Site oficial (opcional)',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 20),

            // 3. Atendimento e serviços
            Text('Atendimento e serviços', style: text.titleMedium),
            const SizedBox(height: 8),
            Text('Formas de atendimento', style: text.bodySmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SupportCatalog.modalidades.entries
                  .map<Widget>(
                    (MapEntry<String, String> entry) => FilterChip(
                      label: Text(entry.value),
                      selected: _selectedModes.contains(entry.key),
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedModes.add(entry.key);
                          } else {
                            _selectedModes.remove(entry.key);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            if (widget.serviceTypes.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              Text('Tipos de serviço oferecidos', style: text.bodySmall),
              const SizedBox(height: 4),
              for (final TipoServicoModel ts in widget.serviceTypes)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ts.nome),
                  value: _selectedServiceIds.contains(ts.id),
                  onChanged: (bool? checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedServiceIds.add(ts.id);
                      } else {
                        _selectedServiceIds.remove(ts.id);
                      }
                    });
                  },
                ),
            ],
            const SizedBox(height: 20),

            // 4. Localização no mapa (Map Picker interativo — US-09.4)
            Text('Localização no mapa', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Toque no mapa para preencher latitude e longitude automaticamente. Unidades sem coordenadas aparecem na busca, mas não no mapa.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 10),
            AdminMapPicker(
              selectedPoint: _selectedPoint,
              onPointChanged: _onMapPointSelected,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    key: const Key('admin_unit_lat'),
                    controller: _latController,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      hintText: '-8.059700',
                    ),
                    onChanged: (_) => _syncMapFromTextFields(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const Key('admin_unit_lng'),
                    controller: _lngController,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      hintText: '-34.889300',
                    ),
                    onChanged: (_) => _syncMapFromTextFields(),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('admin_clear_pin'),
                onPressed: () => _onMapPointSelected(null),
                icon: const Icon(Icons.location_off_outlined, size: 18),
                label: const Text('Limpar pin'),
              ),
            ),
            if (_coordsError != null) ...<Widget>[
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  _coordsError!,
                  key: const Key('admin_coords_error'),
                  style: text.bodySmall?.copyWith(
                    color: AppColors.erro,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (_submitError != null) ...<Widget>[
              StatusBanner(
                type: StatusBannerType.error,
                title: _submitError!,
              ),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 8),
            AppCoralButton(
              key: const Key('admin_unit_submit'),
              label: _isEditing
                  ? 'Salvar alterações'
                  : 'Cadastrar ponto de apoio',
              isLoading: _isSubmitting,
              fullWidth: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
