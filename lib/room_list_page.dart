import 'package:material_ui/material_ui.dart';
import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.indigo.shade50,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Check-in: ${widget.checkIn} | Guests: ${widget.guests}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Material(
            elevation: 2,
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < _rooms.length; index++) ...[
                  ListTile(
                    leading: Icon(_rooms[index].icon, color: Colors.indigo),
                    title: Text(_rooms[index].name),
                    trailing: Icon(
                      _rooms[index].isExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                    ),
                    onTap: () => setState(() {
                      _rooms[index].isExpanded = !_rooms[index].isExpanded;
                    }),
                  ),
                  if (_rooms[index].isExpanded)
                    ListTile(title: Text(_rooms[index].description)),
                  if (index < _rooms.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
