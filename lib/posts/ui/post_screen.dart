import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rest_api_example/posts/model/post_model.dart';
import 'package:rest_api_example/posts/provider/post_provider.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostProvider>(context, listen: false).fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Posts App"),
        actions: [
          IconButton(
            onPressed: () async {
              await Provider.of<PostProvider>(
                context,
                listen: false,
              ).fetchPosts();
            },
            icon: Icon(Icons.refresh),
          ),
        ],
        actionsPadding: EdgeInsets.only(right: 10.0),
      ),

      body: SafeArea(
        child: Consumer<PostProvider>(
          builder: (context, postProvider, _) {
            // show loading
            if (postProvider.isLoading) {
              return Center(child: CircularProgressIndicator());
            }

            // show error message
            if (postProvider.error.isNotEmpty) {
              return Center(
                child: Column(
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Error: ${postProvider.error}',
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => postProvider.fetchPosts(),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // show posts list
            if (postProvider.posts.isEmpty) {
              return Center(child: Text("No posts available"));
            }

            return ListView.builder(
              itemCount: postProvider.posts.length,
              itemBuilder: (context, index) {
                final posts = postProvider.posts[index];

                return Padding(
                  padding: const EdgeInsets.only(top: 15.0),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),

                      title: Text(
                        posts.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Text(
                        posts.body,
                        style: TextStyle(fontSize: 15),
                      ),

                      trailing: PopupMenuButton(
                        onSelected: (value) {
                          if (value == 'edit') {
                          } else if (value == 'delete') {
                            //todo: delete feature
                            _showDeleteDialog(context, posts, postProvider);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit),
                                SizedBox(width: 8),
                                Text("Edit"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red),
                                SizedBox(width: 8),
                                Text("Delete"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              padding: EdgeInsets.all(16.0),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext ctx,
    PostModel post,
    PostProvider postProvider,
  ) async {
    await showDialog(
      context: ctx,
      builder: (_) {
        return AlertDialog(
          title: Text('Delete Post'),
          content: Text(
            'Are yiu sure you want to delete this post?\n\n${post.title}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await postProvider.deletePost(post.id);

                if (!mounted) return;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
