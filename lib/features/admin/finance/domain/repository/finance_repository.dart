import 'package:alkheir_mosque/features/admin/finance/domain/entities/finance_entity.dart';
import 'package:alkheir_mosque/features/admin/finance/data/mapper/finance_mapper.dart';
import 'package:alkheir_mosque/app/core/function/function.dart';
import 'package:alkheir_mosque/app/core/http/data/mapper/shared_mapper.dart';
import 'package:alkheir_mosque/app/core/utils/json_helpers.dart';

import '../../data/apis/finance_apis.dart';

abstract class FinanceRepository {
  Future<FinanceSummary> summary();

  Future<PagedResult<LedgerEntry>> transactions({
    int page = 1,
    int? cashBoxId,
    String? direction,
    String? dateFrom,
    String? dateTo,
  });

  Future<PagedResult<CashBoxTransfer>> transfers({int page = 1});

  Future<PagedResult<CurrencyExchange>> exchanges({int page = 1});

  Future<PagedResult<FinanceRequestItem>> requests({
    int page = 1,
    String? type,
    String? status,
  });
}

class FinanceRepositoryImpl implements FinanceRepository {
  static const _perPage = 20;

  final FinanceApis api;

  FinanceRepositoryImpl(this.api);

  @override
  Future<FinanceSummary> summary() async {
    final result = await handleRepoData(() => api.summary());
    return result.data.toDomain();
  }

  @override
  Future<PagedResult<LedgerEntry>> transactions({
    int page = 1,
    int? cashBoxId,
    String? direction,
    String? dateFrom,
    String? dateTo,
  }) async {
    final result = await handleRepoData(() => api.transactions(
          page,
          _perPage,
          cashBoxId: cashBoxId,
          direction: direction,
          dateFrom: dateFrom,
          dateTo: dateTo,
        ));
    return result.toPaged((e) => e.toDomain());
  }

  @override
  Future<PagedResult<CashBoxTransfer>> transfers({int page = 1}) async {
    final result = await handleRepoData(() => api.transfers(page, _perPage));
    return result.toPaged((e) => e.toDomain());
  }

  @override
  Future<PagedResult<CurrencyExchange>> exchanges({int page = 1}) async {
    final result = await handleRepoData(() => api.exchanges(page, _perPage));
    return result.toPaged((e) => e.toDomain());
  }

  @override
  Future<PagedResult<FinanceRequestItem>> requests({
    int page = 1,
    String? type,
    String? status,
  }) async {
    final result = await handleRepoData(
        () => api.requests(page, _perPage, type: type, status: status));
    return result.toPaged((e) => e.toDomain());
  }
}
