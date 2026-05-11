import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/report_update_model.dart';
import '../../../data/repositories/report_repository.dart';

// Events
abstract class ReportEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchReports extends ReportEvent {
  final String? search;
  final String? category;
  final String? type;
  FetchReports({this.search, this.category, this.type});
  @override
  List<Object?> get props => [search, category, type];
}

class FetchCategories extends ReportEvent {}

class FetchMyReports extends ReportEvent {
  final String token;
  final String? status;
  FetchMyReports({required this.token, this.status});
  @override
  List<Object?> get props => [token, status];
}

class DeleteReportSubmitted extends ReportEvent {
  final String token;
  final String slug;
  DeleteReportSubmitted({required this.token, required this.slug});
  @override
  List<Object?> get props => [token, slug];
}

class CreateReportSubmitted extends ReportEvent {
  final String token;
  final int categoryId;
  final String type;
  final String title;
  final String description;
  final String lastSeenLocation;
  final double latitude;
  final double longitude;
  final XFile? image;
  final List<XFile>? galleryImages;

  CreateReportSubmitted({
    required this.token,
    required this.categoryId,
    required this.type,
    required this.title,
    required this.description,
    required this.lastSeenLocation,
    required this.latitude,
    required this.longitude,
    this.image,
    this.galleryImages,
  });

  @override
  List<Object?> get props => [token, categoryId, type, title, description, lastSeenLocation, latitude, longitude, image, galleryImages];
}

class FetchSightings extends ReportEvent {
  final String token;
  final String reportSlug;
  FetchSightings({required this.token, required this.reportSlug});
  @override
  List<Object?> get props => [token, reportSlug];
}

class FetchMySightings extends ReportEvent {
  final String token;
  FetchMySightings({required this.token});
  @override
  List<Object?> get props => [token];
}

class CreateSightingSubmitted extends ReportEvent {
  final String token;
  final String reportSlug;
  final String description;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final XFile? image;

  CreateSightingSubmitted({
    required this.token,
    required this.reportSlug,
    required this.description,
    required this.locationName,
    this.latitude,
    this.longitude,
    this.image,
  });

  @override
  List<Object?> get props => [token, reportSlug, description, locationName, latitude, longitude, image];
}

class ValidateSightingSubmitted extends ReportEvent {
  final String token;
  final int updateId;
  final String status;
  final String reportSlug; // To refresh list

  ValidateSightingSubmitted({
    required this.token,
    required this.updateId,
    required this.status,
    required this.reportSlug,
  });

  @override
  List<Object?> get props => [token, updateId, status, reportSlug];
}

class DeleteSightingSubmitted extends ReportEvent {
  final String token;
  final int updateId;
  final String reportSlug; // To refresh list

  DeleteSightingSubmitted({
    required this.token,
    required this.updateId,
    required this.reportSlug,
  });

  @override
  List<Object?> get props => [token, updateId, reportSlug];
}

class UpdateReportStatus extends ReportEvent {
  final String token;
  final String reportSlug;
  final String status;

  UpdateReportStatus({
    required this.token,
    required this.reportSlug,
    required this.status,
  });

  @override
  List<Object?> get props => [token, reportSlug, status];
}

class ClearReportMessages extends ReportEvent {}

// States
class ReportState extends Equatable {
  final List<ReportModel> reports;
  final List<ReportModel> myReports;
  final List<CategoryModel> categories;
  final List<ReportUpdateModel> sightings;
  final List<ReportUpdateModel> mySightings;
  final bool isReportsLoading;
  final bool isMyReportsLoading;
  final bool isCategoriesLoading;
  final bool isSightingsLoading;
  final bool isMySightingsLoading;
  final bool isCreateLoading;
  final bool isDeleteLoading;
  final String? selectedCategory;
  final String? searchFilter;
  final String? errorMessage;
  final String? successMessage;

  const ReportState({
    this.reports = const [],
    this.myReports = const [],
    this.categories = const [],
    this.sightings = const [],
    this.mySightings = const [],
    this.isReportsLoading = false,
    this.isMyReportsLoading = false,
    this.isCategoriesLoading = false,
    this.isSightingsLoading = false,
    this.isMySightingsLoading = false,
    this.isCreateLoading = false,
    this.isDeleteLoading = false,
    this.selectedCategory,
    this.searchFilter,
    this.errorMessage,
    this.successMessage,
  });

  ReportState copyWith({
    List<ReportModel>? reports,
    List<ReportModel>? myReports,
    List<CategoryModel>? categories,
    List<ReportUpdateModel>? sightings,
    List<ReportUpdateModel>? mySightings,
    bool? isReportsLoading,
    bool? isMyReportsLoading,
    bool? isCategoriesLoading,
    bool? isSightingsLoading,
    bool? isMySightingsLoading,
    bool? isCreateLoading,
    bool? isDeleteLoading,
    String? selectedCategory,
    String? searchFilter,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearCategory = false,
  }) {
    return ReportState(
      reports: reports ?? this.reports,
      myReports: myReports ?? this.myReports,
      categories: categories ?? this.categories,
      sightings: sightings ?? this.sightings,
      mySightings: mySightings ?? this.mySightings,
      isReportsLoading: isReportsLoading ?? this.isReportsLoading,
      isMyReportsLoading: isMyReportsLoading ?? this.isMyReportsLoading,
      isCategoriesLoading: isCategoriesLoading ?? this.isCategoriesLoading,
      isSightingsLoading: isSightingsLoading ?? this.isSightingsLoading,
      isMySightingsLoading: isMySightingsLoading ?? this.isMySightingsLoading,
      isCreateLoading: isCreateLoading ?? this.isCreateLoading,
      isDeleteLoading: isDeleteLoading ?? this.isDeleteLoading,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      searchFilter: searchFilter ?? this.searchFilter,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        reports,
        myReports,
        categories,
        sightings,
        mySightings,
        isReportsLoading,
        isMyReportsLoading,
        isCategoriesLoading,
        isSightingsLoading,
        isMySightingsLoading,
        isCreateLoading,
        isDeleteLoading,
        selectedCategory,
        searchFilter,
        errorMessage,
        successMessage,
      ];
}

// Bloc
class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository reportRepository;

  ReportBloc({required this.reportRepository}) : super(const ReportState()) {
    on<FetchReports>(_onFetchReports);
    on<FetchCategories>(_onFetchCategories);
    on<FetchMyReports>(_onFetchMyReports);
    on<CreateReportSubmitted>(_onCreateReportSubmitted);
    on<DeleteReportSubmitted>(_onDeleteReportSubmitted);
    on<FetchSightings>(_onFetchSightings);
    on<FetchMySightings>(_onFetchMySightings);
    on<CreateSightingSubmitted>(_onCreateSightingSubmitted);
    on<ValidateSightingSubmitted>(_onValidateSightingSubmitted);
    on<DeleteSightingSubmitted>(_onDeleteSightingSubmitted);
    on<UpdateReportStatus>(_onUpdateReportStatus);
    on<ClearReportMessages>(_onClearMessages);
  }

  void _onClearMessages(ClearReportMessages event, Emitter<ReportState> emit) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  Future<void> _onFetchReports(FetchReports event, Emitter<ReportState> emit) async {
    emit(state.copyWith(
      isReportsLoading: true, 
      selectedCategory: event.category,
      clearCategory: event.category == null, // Clear if null is passed
      searchFilter: event.search,
      clearSuccess: true, // Penting: Hapus pesan sukses lama
      clearError: true,   // Penting: Hapus pesan error lama
    ));
    final reports = await reportRepository.getReports(
      search: event.search,
      category: event.category,
      type: event.type,
    );
    emit(state.copyWith(reports: reports, isReportsLoading: false));
  }

  Future<void> _onFetchCategories(FetchCategories event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isCategoriesLoading: true));
    final categories = await reportRepository.getCategories();
    emit(state.copyWith(categories: categories, isCategoriesLoading: false));
  }

  Future<void> _onFetchMyReports(FetchMyReports event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isMyReportsLoading: true, clearSuccess: true, clearError: true));
    final reports = await reportRepository.getMyReports(event.token, status: event.status);
    emit(state.copyWith(myReports: reports, isMyReportsLoading: false));
  }

  Future<void> _onCreateReportSubmitted(CreateReportSubmitted event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isCreateLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.createReport(
      token: event.token,
      categoryId: event.categoryId,
      type: event.type,
      title: event.title,
      description: event.description,
      lastSeenLocation: event.lastSeenLocation,
      latitude: event.latitude,
      longitude: event.longitude,
      image: event.image,
      galleryImages: event.galleryImages,
    );

    if (response['success'] == true) {
      emit(state.copyWith(
        isCreateLoading: false,
        successMessage: response['message'] ?? 'Laporan berhasil dibuat',
      ));
    } else {
      emit(state.copyWith(
        isCreateLoading: false,
        errorMessage: response['message'] ?? 'Gagal membuat laporan',
      ));
    }
  }

  Future<void> _onDeleteReportSubmitted(DeleteReportSubmitted event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isDeleteLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.deleteReport(event.token, event.slug);
    if (response['success'] == true) {
      final updatedMyReports = state.myReports.where((r) => r.slug != event.slug).toList();
      emit(state.copyWith(
        myReports: updatedMyReports,
        isDeleteLoading: false,
        successMessage: response['message'],
      ));
    } else {
      emit(state.copyWith(
        isDeleteLoading: false,
        errorMessage: response['message'],
      ));
    }
  }

  Future<void> _onFetchSightings(FetchSightings event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isSightingsLoading: true, clearSuccess: true, clearError: true));
    final sightings = await reportRepository.getSightings(event.token, event.reportSlug);
    emit(state.copyWith(sightings: sightings, isSightingsLoading: false));
  }

  Future<void> _onFetchMySightings(FetchMySightings event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isMySightingsLoading: true, clearSuccess: true, clearError: true));
    final mySightings = await reportRepository.getMySightings(event.token);
    emit(state.copyWith(mySightings: mySightings, isMySightingsLoading: false));
  }

  Future<void> _onCreateSightingSubmitted(CreateSightingSubmitted event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isSightingsLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.addSighting(
      token: event.token,
      reportSlug: event.reportSlug,
      description: event.description,
      locationName: event.locationName,
      latitude: event.latitude,
      longitude: event.longitude,
      image: event.image,
    );

    if (response['success'] == true) {
      final sightings = await reportRepository.getSightings(event.token, event.reportSlug);
      emit(state.copyWith(
        sightings: sightings,
        isSightingsLoading: false,
        successMessage: response['message'],
      ));
    } else {
      emit(state.copyWith(
        isSightingsLoading: false,
        errorMessage: response['message'],
      ));
    }
  }

  Future<void> _onValidateSightingSubmitted(ValidateSightingSubmitted event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isSightingsLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.validateSighting(event.token, event.updateId, event.status);
    
    if (response['success'] == true) {
      final sightings = await reportRepository.getSightings(event.token, event.reportSlug);
      emit(state.copyWith(
        sightings: sightings,
        isSightingsLoading: false,
        successMessage: response['message'],
      ));
    } else {
      emit(state.copyWith(
        isSightingsLoading: false,
        errorMessage: response['message'],
      ));
    }
  }

  Future<void> _onDeleteSightingSubmitted(DeleteSightingSubmitted event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isSightingsLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.deleteSighting(event.token, event.updateId);
    
    if (response['success'] == true) {
      final sightings = await reportRepository.getSightings(event.token, event.reportSlug);
      emit(state.copyWith(
        sightings: sightings,
        isSightingsLoading: false,
        successMessage: response['message'],
      ));
    } else {
      emit(state.copyWith(
        isSightingsLoading: false,
        errorMessage: response['message'],
      ));
    }
  }

  Future<void> _onUpdateReportStatus(UpdateReportStatus event, Emitter<ReportState> emit) async {
    emit(state.copyWith(isSightingsLoading: true, clearSuccess: true, clearError: true));
    final response = await reportRepository.updateReportStatus(event.token, event.reportSlug, event.status);
    
    if (response['success'] == true) {
      final reports = await reportRepository.getMyReports(event.token);
      emit(state.copyWith(
        myReports: reports,
        isSightingsLoading: false,
        successMessage: response['message'],
      ));
    } else {
      emit(state.copyWith(
        isSightingsLoading: false,
        errorMessage: response['message'],
      ));
    }
  }
}
