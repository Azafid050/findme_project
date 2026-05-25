import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../logic/blocs/report/report_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../core/constants/app_constants.dart';
import 'report_detail_screen.dart';

class MySightingsPage extends StatefulWidget {
  const MySightingsPage({super.key});

  @override
  State<MySightingsPage> createState() => _MySightingsPageState();
}

class _MySightingsPageState extends State<MySightingsPage> {
  @override
  void initState() {
    super.initState();
    _fetchMySightings();
  }

  void _fetchMySightings() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ReportBloc>().add(FetchMySightings(token: authState.token));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text('Komentar Saya', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF00CCFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<ReportBloc, ReportState>(
        builder: (context, state) {
          if (state.isMySightingsLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00CCFF)));
          }

          if (state.mySightings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.comment_bank_outlined, size: 80, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada komentar yang Anda laporkan',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _fetchMySightings();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.mySightings.length,
              itemBuilder: (context, index) {
                final sighting = state.mySightings[index];
                final report = sighting.report;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: InkWell(
                    onTap: () {
                      if (report != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReportDetailScreen(report: report),
                          ),
                        ).then((_) {
                          // refresh if needed when coming back
                          _fetchMySightings();
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(15),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: sighting.status == 'valid'
                                      ? Colors.green.withOpacity(0.1)
                                      : sighting.status == 'rejected'
                                          ? Colors.red.withOpacity(0.1)
                                          : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  sighting.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: sighting.status == 'valid'
                                        ? Colors.green
                                        : sighting.status == 'rejected'
                                            ? Colors.red
                                            : Colors.orange,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                timeago.format(sighting.createdAt, locale: 'id'),
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (report != null) ...[
                            Text(
                              'Laporan: ${report.title}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                          ],
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  sighting.locationName,
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            sighting.updateDescription,
                            style: const TextStyle(fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (sighting.imagePath != null) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(
                                  '${AppConstants.storageUrl}/${sighting.imagePath}',
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(color: Colors.grey[200], child: const Icon(Icons.broken_image)),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
