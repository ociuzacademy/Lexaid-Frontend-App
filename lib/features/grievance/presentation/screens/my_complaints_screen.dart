import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/ui/empty_view.dart';
import 'package:online_complaint_registration/core/ui/error_view.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/complaint_card.dart';

/// List of the user's complaints ("View Status"). Pull down to refresh.
class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({
    required this.userId,
    required this.onComplaintTap,
    super.key,
  });

  final int userId;
  final ValueChanged<Complaint> onComplaintTap;

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context
      .read<MyComplaintsBloc>()
      .add(MyComplaintsRequestedEvent(widget.userId));

  Future<void> _refresh() async {
    final bloc = context.read<MyComplaintsBloc>();
    _load();
    await bloc.stream.firstWhere((state) => state is! MyComplaintsLoadingState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myComplaintsTitle)),
      body: BlocBuilder<MyComplaintsBloc, MyComplaintsState>(
        builder: (context, state) => switch (state) {
          MyComplaintsInitialState() ||
          MyComplaintsLoadingState() =>
            const Center(child: CircularProgressIndicator()),
          MyComplaintsFailureState(:final failure) => ErrorView(
              message: failure.toDisplayMessage(),
              onRetry: _load,
            ),
          MyComplaintsLoadedState(:final complaints) => RefreshIndicator(
              onRefresh: _refresh,
              child: complaints.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: const EmptyView(
                            icon: Icons.inbox_outlined,
                            title: AppStrings.noComplaintsTitle,
                            message: AppStrings.noComplaints,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      itemCount: complaints.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) => ComplaintCard(
                        complaint: complaints[index],
                        onTap: () => widget.onComplaintTap(complaints[index]),
                      ),
                    ),
            ),
        },
      ),
    );
  }
}
