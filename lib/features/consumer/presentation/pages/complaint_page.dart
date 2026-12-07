import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/ist.dart';
import '../../../../shared/bloc/notice.dart';
import '../../../../shared/widgets/common.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../domain/entities/history.dart';
import '../../domain/usecases/consumer_usecases.dart';
import '../labels.dart';

class ComplaintFormState extends Equatable {
  const ComplaintFormState({this.type = ComplaintType.spoilt, this.photo, this.busy = false, this.reload = 0, this.notice});
  final ComplaintType type;
  final String? photo; // base64
  final bool busy;
  final int reload; // bumps after a successful send so the list below reloads
  final Notice? notice;

  ComplaintFormState copyWith({ComplaintType? type, String? photo, bool clearPhoto = false, bool? busy, int? reload, Notice? notice}) => ComplaintFormState(
        type: type ?? this.type,
        photo: clearPhoto ? null : (photo ?? this.photo),
        busy: busy ?? this.busy,
        reload: reload ?? this.reload,
        notice: notice,
      );

  @override
  List<Object?> get props => [type, photo, busy, reload, notice];
}

/// The complaint form: chosen type, attached photo and the sending state.
class ComplaintCubit extends Cubit<ComplaintFormState> {
  ComplaintCubit(this._uc) : super(const ComplaintFormState());
  final ConsumerUseCases _uc;

  void setType(ComplaintType t) => emit(state.copyWith(type: t));
  void setPhoto(String base64) => emit(state.copyWith(photo: base64));
  void removePhoto() => emit(state.copyWith(clearPhoto: true));

  Future<void> submit(String note, {required String sentMessage}) async {
    emit(state.copyWith(busy: true));
    try {
      await _uc.submitComplaint(type: state.type, note: note.trim(), deliveryDate: istToday(), photoBase64: state.photo);
      emit(ComplaintFormState(type: state.type, reload: state.reload + 1, notice: Notice.success(sentMessage)));
    } catch (e) {
      emit(state.copyWith(busy: false, notice: Notice.failure(e)));
    }
  }
}

class ComplaintPage extends StatelessWidget {
  const ComplaintPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (c) => ComplaintCubit(c.read<ConsumerUseCases>()),
        child: NoticeListener<ComplaintCubit, ComplaintFormState>(pick: (s) => s.notice, child: const _ComplaintForm()),
      );
}

class _ComplaintForm extends StatefulWidget {
  const _ComplaintForm();

  @override
  State<_ComplaintForm> createState() => _ComplaintFormState();
}

class _ComplaintFormState extends State<_ComplaintForm> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final cubit = context.read<ComplaintCubit>();
    final shot = await ImagePicker().pickImage(source: source, imageQuality: 55, maxWidth: 1024);
    if (shot == null) return;
    cubit.setPhoto(base64Encode(await shot.readAsBytes()));
  }

  @override
  Widget build(BuildContext context) {
    final uc = context.read<ConsumerUseCases>();
    final cubit = context.read<ComplaintCubit>();
    final f = context.watch<ComplaintCubit>().state;
    final colors = context.colors;
    return BlocListener<ComplaintCubit, ComplaintFormState>(
      listenWhen: (prev, next) => next.reload != prev.reload,
      listener: (context, state) => _note.clear(),
      child: _scaffold(context, uc, cubit, f, colors),
    );
  }

  Widget _scaffold(BuildContext context, ConsumerUseCases uc, ComplaintCubit cubit, ComplaintFormState f, AppColors colors) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('more.complaint'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final t in ComplaintType.values) ChoiceChip(label: Text(complaintTypeLabel(context, t)), selected: f.type == t, onSelected: (_) => cubit.setType(t))]),
        const SizedBox(height: 14),
        TextField(controller: _note, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: context.tr('complaint.what'))),
        const SizedBox(height: 8),
        if (f.photo != null)
          Stack(children: [
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(base64Decode(f.photo!), height: 170, width: double.infinity, fit: BoxFit.cover)),
            Positioned(right: 6, top: 6, child: IconButton.filledTonal(onPressed: cubit.removePhoto, icon: const Icon(Icons.close_rounded))),
          ])
        else
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined), label: Text(context.tr('complaint.camera')))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.gallery), icon: const Icon(Icons.image_outlined), label: Text(context.tr('complaint.gallery')))),
          ]),
        const SizedBox(height: 16),
        FilledButton(onPressed: f.busy ? null : () => cubit.submit(_note.text, sentMessage: context.tr('complaint.sent')), child: Text(f.busy ? context.tr('complaint.sending') : context.tr('complaint.send'))),
        SectionTitle(context.tr('complaint.yours')),
        SizedBox(
          height: 360,
          child: AsyncView<List<Complaint>>(
            key: ValueKey(f.reload),
            load: uc.getComplaints.call,
            builder: (context, list) {
              if (list.isEmpty) return Align(alignment: Alignment.topCenter, child: Text(context.tr('complaint.none'), style: TextStyle(color: colors.muted)));
              return ListView(children: [
                for (final c in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: IconTile(icon: c.resolved ? Icons.check_circle_rounded : Icons.hourglass_top_rounded, color: c.resolved ? colors.success : colors.warning),
                        title: Text(complaintTypeLabel(context, c.type), style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(c.resolved
                            ? '${c.resolutionNote ?? context.tr('complaint.resolved')}${c.refundPaise > 0 ? ' · ${context.tr('complaint.refunded', {'amount': rupees(c.refundPaise)})}' : ''}'
                            : '${context.tr('complaint.open')} — ${c.note ?? ''}'),
                      ),
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
