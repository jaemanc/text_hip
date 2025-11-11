import 'package:flutter/material.dart';
import 'package:text_hip/ui/widgets/post_card.dart';
import 'package:text_hip/ui/widgets/story_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Text(
            'TextHip',
            style: Theme.of(context).appBarTheme.titleTextStyle,
          ),
          centerTitle: false,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: StoryBar(
              users: const [
                'you',
                'dawn',
                'mike',
                'hana',
                'lee',
                'sofia',
                'ram',
                'sam',
                'noah',
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return PostCard(
                username: 'user_$index',
                timeAgo: '${index + 1}h',
                content:
                    '이건 텍스트 기반 포스트 예시입니다. 사진 업로드는 비활성화되어 있어요. #textonly ${index + 1}',
                likeCount: 12 + index,
                commentCount: 3 + (index % 5),
              );
            },
            childCount: 20,
          ),
        ),
      ],
    );
  }
}

