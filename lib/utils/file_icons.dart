import 'package:flutter/material.dart';

class FileIcons {
  static IconData fromMimeType(String? mimeType) {
    final mime = mimeType?.toLowerCase() ?? '';
    if (mime.startsWith('image/')) return Icons.image_outlined;
    if (mime.startsWith('video/')) return Icons.movie_outlined;
    if (mime.startsWith('audio/')) return Icons.audiotrack_outlined;
    if (mime.contains('pdf')) return Icons.picture_as_pdf_outlined;
    if (mime.contains('zip') || mime.contains('rar') || mime.contains('7z') || mime.contains('tar') || mime.contains('gz')) {
      return Icons.folder_zip_outlined;
    }
    if (mime.contains('json')) return Icons.data_object_outlined;
    if (mime.startsWith('text/') || mime.contains('javascript') || mime.contains('xml') || mime.contains('code')) {
      return Icons.code_outlined;
    }
    if (mime.contains('spreadsheet') || mime.contains('excel') || mime.contains('csv')) {
      return Icons.table_chart_outlined;
    }
    if (mime.contains('document') || mime.contains('word') || mime.contains('docx')) {
      return Icons.description_outlined;
    }
    if (mime.contains('presentation') || mime.contains('powerpoint') || mime.contains('pptx')) {
      return Icons.slideshow_outlined;
    }
    if (mime.contains('font') || mime.contains('ttf') || mime.contains('otf')) {
      return Icons.font_download_outlined;
    }
    return Icons.insert_drive_file_outlined;
  }

  static Color colorFromMimeType(String? mimeType) {
    final mime = mimeType?.toLowerCase() ?? '';
    if (mime.startsWith('image/')) return Colors.purple;
    if (mime.startsWith('video/')) return Colors.red;
    if (mime.startsWith('audio/')) return Colors.orange;
    if (mime.contains('pdf')) return Colors.redAccent;
    if (mime.contains('zip') || mime.contains('rar')) return Colors.amber;
    if (mime.contains('json')) return Colors.teal;
    if (mime.startsWith('text/') || mime.contains('javascript') || mime.contains('xml')) return Colors.blue;
    if (mime.contains('spreadsheet') || mime.contains('csv')) return Colors.green;
    if (mime.contains('document') || mime.contains('word')) return Colors.blue;
    if (mime.contains('presentation') || mime.contains('pptx')) return Colors.deepOrange;
    return Colors.grey[800]!;
  }

  static IconData fromExtension(String ext) {
    final e = ext.toLowerCase();
    if (e == 'pdf') return Icons.picture_as_pdf_outlined;
    if (e == 'json') return Icons.data_object_outlined;
    if (e == 'js' || e == 'ts' || e == 'dart' || e == 'html' || e == 'css' || e == 'py' || e == 'java' || e == 'c' || e == 'cpp' || e == 'rb' || e == 'go' || e == 'php' || e == 'sh' || e == 'xml' || e == 'yaml' || e == 'yml') {
      return Icons.code_outlined;
    }
    if (e == 'jpg' || e == 'jpeg' || e == 'png' || e == 'gif' || e == 'svg' || e == 'webp' || e == 'bmp' || e == 'ico') return Icons.image_outlined;
    if (e == 'mp4' || e == 'mkv' || e == 'mov' || e == 'avi' || e == 'webm' || e == 'flv' || e == 'wmv') return Icons.movie_outlined;
    if (e == 'mp3' || e == 'wav' || e == 'flac' || e == 'aac' || e == 'ogg' || e == 'm4a') return Icons.audiotrack_outlined;
    if (e == 'zip' || e == 'rar' || e == '7z' || e == 'tar' || e == 'gz' || e == 'bz2') return Icons.folder_zip_outlined;
    if (e == 'doc' || e == 'docx') return Icons.description_outlined;
    if (e == 'xls' || e == 'xlsx' || e == 'csv') return Icons.table_chart_outlined;
    if (e == 'ppt' || e == 'pptx') return Icons.slideshow_outlined;
    if (e == 'ttf' || e == 'otf' || e == 'woff' || e == 'woff2') return Icons.font_download_outlined;
    if (e == 'txt' || e == 'md' || e == 'log') return Icons.description_outlined;
    if (e == 'apk' || e == 'exe' || e == 'msi' || e == 'dmg') return Icons.android_outlined;
    if (e == 'iso' || e == 'img') return Icons.album_outlined;
    return Icons.insert_drive_file_outlined;
  }

  static Color colorFromExtension(String ext) {
    final e = ext.toLowerCase();
    if (e == 'pdf') return Colors.redAccent;
    if (e == 'json') return Colors.teal;
    if (e == 'js' || e == 'ts' || e == 'dart' || e == 'html' || e == 'css' || e == 'py' || e == 'java' || e == 'c' || e == 'cpp' || e == 'rb' || e == 'go' || e == 'php' || e == 'sh' || e == 'xml' || e == 'yaml' || e == 'yml') return Colors.blue;
    if (e == 'jpg' || e == 'jpeg' || e == 'png' || e == 'gif' || e == 'svg' || e == 'webp' || e == 'bmp' || e == 'ico') return Colors.purple;
    if (e == 'mp4' || e == 'mkv' || e == 'mov' || e == 'avi' || e == 'webm' || e == 'flv' || e == 'wmv') return Colors.red;
    if (e == 'mp3' || e == 'wav' || e == 'flac' || e == 'aac' || e == 'ogg' || e == 'm4a') return Colors.orange;
    if (e == 'zip' || e == 'rar' || e == '7z' || e == 'tar' || e == 'gz' || e == 'bz2') return Colors.amber;
    if (e == 'doc' || e == 'docx') return Colors.blue;
    if (e == 'xls' || e == 'xlsx' || e == 'csv') return Colors.green;
    if (e == 'ppt' || e == 'pptx') return Colors.deepOrange;
    if (e == 'ttf' || e == 'otf' || e == 'woff' || e == 'woff2') return Colors.indigo;
    if (e == 'txt' || e == 'md' || e == 'log') return Colors.grey[800]!;
    if (e == 'apk' || e == 'exe' || e == 'msi' || e == 'dmg') return Colors.green;
    if (e == 'iso' || e == 'img') return Colors.brown;
    return Colors.grey[800]!;
  }
}