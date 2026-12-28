import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:locus/bloc/attendance_detail_bloc.dart';
import 'package:locus/model/attendancedetail_model.dart';
import 'package:locus/pages/misspunchrequest_page.dart';
import 'package:locus/service/attendance_service.dart';
import 'package:locus/state/attendance_detail_state.dart';
import 'package:locus/themes/app_colors.dart';
import 'package:locus/utils/screen_size_config.dart';
import 'package:locus/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

import '../model/attendance_detail_supp_model.dart';

class AttendanceDetailPage extends StatefulWidget {
  const AttendanceDetailPage({Key? key}) : super(key: key);

  @override
  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();
}

class _AttendanceDetailPageState extends State<AttendanceDetailPage> {

  late final AttendanceDetailBloc attendanceDetailBloc;

  var selectedMonth = DateFormat('MMM').format(DateTime.now()).toUpperCase();

  int selectedYear = DateTime.now().year;

  List<int> get availableYears => [
    DateTime.now().year,
    DateTime.now().year - 1,
  ];

  final date = DateFormat("dd-MM-yyyy").format(DateTime.now());

  @override
  void initState(){
  final attendanceService = Provider.of<AttendanceService>(context, listen: false);
  attendanceDetailBloc = AttendanceDetailBloc(attendanceService);
  attendanceDetailBloc.init(selectedMonth, selectedYear);
  super.initState();
  }

  String calculateWorkingHours(String inTime, String outTime) {
    if (inTime.isEmpty || outTime.isEmpty) return "";

    try {
      DateFormat format = DateFormat("HH:mm:ss");

      DateTime inDate = format.parse(inTime);
      DateTime outDate = format.parse(outTime);

      Duration diff = outDate.difference(inDate);

      String twoDigits(int n) => n.toString().padLeft(2, '0');

      String hours = twoDigits(diff.inHours);
      String minutes = twoDigits(diff.inMinutes.remainder(60));

      return "$hours:$minutes";
    } catch (e) {
      return "";
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: "Attendance Details"),
      body: _buildBody(),
    );
  }

  _buildBody(){
    return BlocConsumer<AttendanceDetailBloc, AttendanceDetailState>(
    bloc: attendanceDetailBloc,
    listener: (_, state){},
    builder: (_, state){
      return state.when(
          loading: _buildLoading,
          content: _buildContent,
          success: _buildContent,
          failed: (form, __) => _buildContent(form));
    },
    );
  }

  Widget _buildLoading(AttendanceDetailSuppModel model){
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildContent(AttendanceDetailSuppModel model){
    return Column(
      children: [
        _buildMonthDialogBox(model),
        _buildList(model)
      ],
    );
  }

  Widget _buildList(AttendanceDetailSuppModel attendanceDetailList){
    return Expanded(
      child: ListView(
        shrinkWrap: true,
        children: attendanceDetailList.attendance.map((model) => _buildListCard(model,attendanceDetailList.useMissPunch.toString(),attendanceDetailList.limit.toString())).toList(),
      ),
    );
  }

  Widget _buildListCard(AttendanceDetailModel model, String useMissPunch, String limit){
    return Card(
      margin: EdgeInsets.all(10.dw),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.dw)),
      elevation: 10.dw,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          // DATE HEADER
          _buildDate(model),

          // SHOW WORKING HOURS ONLY IF CHECKOUT EXISTS

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCheckIn(model),
              _buildCheckOut(model)
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if(model.attendanceDate == date && model.inTime.isEmpty)_buildRequestButton(model,useMissPunch,limit),
              if(model.outTime.isEmpty && model.inTime.isNotEmpty) _buildRequestButton(model,useMissPunch,limit),
              if(model.outTime.isEmpty && model.inTime.isEmpty && model.attendanceDate != date) _buildNotCheckedInandChekedOut(model,useMissPunch,limit)
            ],
          )
        ],
      ),
    );
  }


  _buildHeadingText(String title){
    return Padding(
      padding: EdgeInsets.all(5.0.dw),
      child: SizedBox(
          width: 150.dw,
          child: Text(title,style: TextStyle(fontWeight: FontWeight.w400,fontSize: 16.dw),)),
    );
  }

  _buildText(String title){
    return Container(
      width: 150.dw,
      margin: EdgeInsets.only(left: 10.dw,bottom: 8.dw),
      child: Text(title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 16.dw,
          fontWeight: FontWeight.w200,color: AppColors.navyblue),),
    );
  }

  _buildDate(AttendanceDetailModel model){
    final workingHours = calculateWorkingHours(model.inTime, model.outTime);
    return Container(
      width: ScreenSizeConfig.getFullWidth,
      decoration: BoxDecoration(
        color:AppColors.brown,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.dh),
            topRight: Radius.circular(20.dh),
        )
      ),
      child: Padding(
        padding: EdgeInsets.all(5.0.dh),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(model.attendanceDate,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18.dw, fontWeight: FontWeight.w500, color: AppColors.black),),
            if (workingHours.isNotEmpty)
              Padding(
                padding: EdgeInsets.all(6.dw),
                child: Text(
                  "T.W.H :  $workingHours",
                  style: TextStyle(
                      fontSize: 18.dw,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black
                  ),
                ),
              ),

          ],
        ),
      ),
    );
  }

  _buildCheckIn(AttendanceDetailModel model){
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildHeadingText("First Check-In"),
        _buildText(model.inTime),
        _buildText(model.inAddress),
      ],
    );
  }

  _buildCheckOut(AttendanceDetailModel model){
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildHeadingText("Last Check-Out"),
        _buildText(model.outTime),
        _buildText(model.outAddress),
      ],
    );
  }

  _buildRequestButton(AttendanceDetailModel model, String useMissPunch,String limit){
    return ElevatedButton(
        onPressed: (){
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => RequestMisspunchPage(model, useMissPunch, limit,)));
          attendanceDetailBloc.init();
        },
        style: ElevatedButton.styleFrom(
          minimumSize: Size(100.dw, 30.dh), backgroundColor: AppColors.green,
        ),
        child:Text("Request",style: TextStyle(
          fontSize: 16.dw,
          fontWeight: FontWeight.w300
        ), textAlign: TextAlign.center,));
  }

  Widget _buildMonthDialogBox(AttendanceDetailSuppModel model) {
    return Padding(
      padding: EdgeInsets.all(10.0.dw),
      child: Row(
        children: [

          // MONTH DROPDOWN
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () {
                _showMonthDialogue(model);
              },
              child: Material(
                elevation: 5,
                borderRadius: BorderRadius.circular(10.dw),
                child: Padding(
                  padding: EdgeInsets.all(12.dw),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedMonth,
                        style: TextStyle(fontSize: 16.dw),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 12.dw),

          // YEAR DROPDOWN
          Expanded(
            flex: 1,
            child: Material(
              elevation: 5,
              borderRadius: BorderRadius.circular(10.dw),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.dw),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedYear,
                    isExpanded: true,
                    items: availableYears.map((year) {
                      return DropdownMenuItem<int>(
                        value: year,
                        child: Text(
                          year.toString(),
                          style: TextStyle(fontSize: 16.dw),
                        ),
                      );
                    }).toList(),
                    onChanged: (year) {
                      if (year != null) {
                        setState(() {
                          selectedYear = year;
                        });

                        attendanceDetailBloc.init(
                          selectedMonth,
                          selectedYear,
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showMonthDialogue(AttendanceDetailSuppModel model) async {
    await showDialog(
        context: context,
       // barrierDismissible: true,
        builder: (context) {
          return AlertDialog(
            titlePadding: EdgeInsets.all(8.0.dw),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.dw),side: BorderSide(color: AppColors.black)),
            title: SizedBox(
              width: ScreenSizeConfig.getFullWidth,
              height: 300.dh,
              child: ListView.builder(
                  itemCount: model.month.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedMonth =
                                  model.month[index].substring(0, 3).toUpperCase();
                            });

                            attendanceDetailBloc.init(
                              selectedMonth,
                              selectedYear,
                            );

                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(8.0.dw),
                            child: Text(
                              model.month[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18.dw,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        Container(height: 1.0,width: ScreenSizeConfig.getFullWidth,color: AppColors.black,)
                      ],
                    );
                  }),
            ),
          );
        }) ??
        false;
  }

  _buildNotCheckedInandChekedOut(AttendanceDetailModel model, String useMissPunch,String limit){
    return Padding(
      padding:EdgeInsets.only(bottom: 10.dw),
      child: ElevatedButton(onPressed: (){
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => RequestMisspunchPage(model, useMissPunch,limit)));
        attendanceDetailBloc.init();
      },
          style: ElevatedButton.styleFrom(
              maximumSize: Size(300.dw, 50.dh), backgroundColor: AppColors.navyblue,
              minimumSize: Size(300.dw, 50.dh)
          ),
          child:Text("Not Checked-In and Checked-Out", style: TextStyle(
            fontSize: 16.dw, fontWeight: FontWeight.w400
          ),)),
    );
  }

}


