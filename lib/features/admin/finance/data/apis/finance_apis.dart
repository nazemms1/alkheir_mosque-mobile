import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:alkheir_mosque/app/core/http/data/models/base_api_model.dart';
import 'package:alkheir_mosque/app/core/http/end_points.dart';

import '../models/finance_model.dart';

part 'finance_apis.g.dart';

@RestApi()
abstract class FinanceApis {
  factory FinanceApis(Dio dio) = _FinanceApis;

  @GET(EndPoints.financeSummary)
  Future<BaseApiModel<FinanceSummaryModel>> summary();

  @GET(EndPoints.financeTransactions)
  Future<BaseApiModel<List<LedgerEntryModel>>> transactions(
    @Query('page') int page,
    @Query('per_page') int perPage, {
    @Query('cash_box_id') int? cashBoxId,
    @Query('direction') String? direction,
    @Query('date_from') String? dateFrom,
    @Query('date_to') String? dateTo,
  });

  @GET(EndPoints.financeTransfers)
  Future<BaseApiModel<List<CashBoxTransferModel>>> transfers(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  @GET(EndPoints.financeExchanges)
  Future<BaseApiModel<List<CurrencyExchangeModel>>> exchanges(
    @Query('page') int page,
    @Query('per_page') int perPage,
  );

  @GET(EndPoints.financeRequests)
  Future<BaseApiModel<List<FinanceRequestItemModel>>> requests(
    @Query('page') int page,
    @Query('per_page') int perPage, {
    @Query('type') String? type,
    @Query('status') String? status,
  });
}
