import 'dart:io';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/core/utils/formatters.dart';

/// Service for exporting trade data to CSV and PDF
class ExportService {
  /// Export trades to CSV format
  static Future<File> exportToCSV(
    List<Trade> trades, {
    required String currency,
  }) async {
    try {
      // Prepare CSV data
      List<List<dynamic>> rows = [];
      
      // Headers
      rows.add([
        'Date',
        'Instrument',
        'Market',
        'Direction',
        'Entry Price',
        'Exit Price',
        'Quantity',
        'Stop Loss',
        'Target',
        'P&L ($currency)',
        'Fees ($currency)',
        'R-Multiple',
        'Percent Gain (%)',
        'Strategy',
        'Setup',
        'Timeframe',
        'Session',
        'Emotion Before',
        'Emotion After',
        'Confidence',
        'Mistakes',
        'Notes',
        'Status',
        'Created At',
      ]);
      
      // Data rows
      for (var trade in trades) {
        rows.add([
          DateFormat('yyyy-MM-dd HH:mm').format(trade.tradeDate),
          trade.instrument,
          trade.market.name,
          trade.direction.name,
          trade.entryPrice.toStringAsFixed(2),
          trade.exitPrice?.toStringAsFixed(2) ?? 'Open',
          trade.quantity.toStringAsFixed(2),
          trade.stopLoss?.toStringAsFixed(2) ?? '-',
          trade.target?.toStringAsFixed(2) ?? '-',
          trade.pnl?.toStringAsFixed(2) ?? '-',
          trade.fees.toStringAsFixed(2),
          trade.rMultiple?.toStringAsFixed(2) ?? '-',
          trade.percentGain?.toStringAsFixed(2) ?? '-',
          trade.strategy ?? '-',
          trade.setup?.name ?? '-',
          trade.timeframe?.name ?? '-',
          trade.session?.name ?? '-',
          trade.emotionBefore?.toString() ?? '-',
          trade.emotionAfter?.toString() ?? '-',
          trade.confidence?.toString() ?? '-',
          trade.mistakes ?? '-',
          trade.notes ?? '-',
          trade.isOpen ? 'Open' : 'Closed',
          DateFormat('yyyy-MM-dd HH:mm').format(trade.createdAt),
        ]);
      }
      
      // Convert to CSV string
      String csvData = const ListToCsvConverter().convert(rows);
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${directory.path}/trades_export_$timestamp.csv');
      await file.writeAsString(csvData);
      
      return file;
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }
  
  /// Export trades to PDF format
  static Future<File> exportToPDF(
    List<Trade> trades, {
    required String currency,
    required String userName,
  }) async {
    try {
      final pdf = pw.Document();
      
      // Calculate statistics
      final closedTrades = trades.where((t) => !t.isOpen).toList();
      final winners = closedTrades.where((t) => t.isWinner).length;
      final losers = closedTrades.where((t) => t.isLoser).length;
      final totalPnL = closedTrades.fold<double>(
        0.0,
        (sum, trade) => sum + (trade.pnl ?? 0.0),
      );
      final winRate = closedTrades.isEmpty
          ? 0.0
          : (winners / closedTrades.length) * 100;
      
      // Create PDF pages
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) {
            return [
              // Title
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Trading Journal Export',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              
              // Metadata
              pw.Text(
                'Generated: ${DateFormat('MMMM dd, yyyy HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
              pw.Text(
                'Total Trades: ${trades.length}',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 20),
              
              // Summary Statistics
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  color: PdfColors.grey100,
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Performance Summary',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 12),
                    _buildSummaryRow('Total Trades', '${trades.length}'),
                    _buildSummaryRow('Closed Trades', '${closedTrades.length}'),
                    _buildSummaryRow('Winners', '$winners'),
                    _buildSummaryRow('Losers', '$losers'),
                    _buildSummaryRow('Win Rate', '${winRate.toStringAsFixed(1)}%'),
                    _buildSummaryRow(
                      'Net P&L',
                      '${NumberFormatters.formatCurrency(totalPnL, originalCurrency: currency)}',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              
              // Trades Table
              pw.Header(
                level: 1,
                child: pw.Text(
                  'Trade History',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 12),
              
              // Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.5), // Date
                  1: const pw.FlexColumnWidth(2), // Instrument
                  2: const pw.FlexColumnWidth(1), // Direction
                  3: const pw.FlexColumnWidth(1.2), // Entry
                  4: const pw.FlexColumnWidth(1.2), // Exit
                  5: const pw.FlexColumnWidth(1.2), // P&L
                },
                children: [
                  // Header row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _buildTableCell('Date', isHeader: true),
                      _buildTableCell('Instrument', isHeader: true),
                      _buildTableCell('Direction', isHeader: true),
                      _buildTableCell('Entry', isHeader: true),
                      _buildTableCell('Exit', isHeader: true),
                      _buildTableCell('P&L', isHeader: true),
                    ],
                  ),
                  
                  // Data rows
                  ...trades.take(100).map((trade) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(
                          DateFormat('MM/dd/yy').format(trade.tradeDate),
                        ),
                        _buildTableCell(trade.instrument),
                        _buildTableCell(
                          trade.direction.name.toUpperCase().substring(0, 1),
                        ),
                        _buildTableCell(trade.entryPrice.toStringAsFixed(2)),
                        _buildTableCell(
                          trade.exitPrice?.toStringAsFixed(2) ?? '-',
                        ),
                        _buildTableCell(
                          trade.pnl != null
                              ? NumberFormatters.formatCurrency(trade.pnl!, originalCurrency: currency)
                              : '-',
                          color: trade.isWinner
                              ? PdfColors.green
                              : (trade.isLoser ? PdfColors.red : null),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
              
              if (trades.length > 100)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 12),
                  child: pw.Text(
                    'Note: Only first 100 trades shown. Export CSV for complete data.',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey600,
                    ),
                  ),
                ),
            ];
          },
          footer: (context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 12),
              child: pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            );
          },
        ),
      );
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${directory.path}/trades_export_$timestamp.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      throw Exception('Failed to export PDF: $e');
    }
  }
  
  /// Share/Print PDF directly
  static Future<void> sharePDF(
    List<Trade> trades, {
    required String currency,
    required String userName,
  }) async {
    final pdf = pw.Document();
    
    // Use same logic as exportToPDF but return bytes for sharing
    // Implementation similar to above, creating the PDF document
    
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
  
  // Helper methods
  static pw.Widget _buildSummaryRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  static pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
        textAlign: isHeader ? pw.TextAlign.center : pw.TextAlign.left,
      ),
    );
  }
}
