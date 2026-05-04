import 'package:flutter/material.dart';

import '../../models/article.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.article});

  final StudyArticle article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        title: const Text('Daily Article'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF7FAFF),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Image.asset(
            article.imageAsset,
            width: double.infinity,
            height: 210,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(article.category),
                  backgroundColor: const Color(0xFFDDEEFF),
                  labelStyle: const TextStyle(
                      color: Color(0xFF266291), fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                    color: Color(0xFF0D1C2E),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'by ${article.author} | ${article.dateLabel}',
                  style: const TextStyle(
                    color: Color(0xFF778391),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  article.content,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.62,
                    color: Color(0xFF344252),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
