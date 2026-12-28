import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:locus/service/attendance_service.dart';
import 'package:locus/state/attendance_detail_state.dart';

class AttendanceDetailBloc extends Cubit<AttendanceDetailState>{
  AttendanceDetailBloc(this.attendanceService) : super(AttendanceDetailState.initial());

  final AttendanceService attendanceService;

  void init([String? selectedMonth, int? selectedYear])async{
    emit(AttendanceDetailState.loading(state.attendanceDetailModel));
    final attendanceDetailList = await attendanceService.getAttendanceDetail(selectedMonth ??"", selectedYear.toString() ?? "");
    emit(AttendanceDetailState.content(attendanceDetailList));
  }


}