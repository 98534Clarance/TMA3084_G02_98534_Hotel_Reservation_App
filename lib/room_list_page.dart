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
  bool _showSummary = false;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _showSummary = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            opacity: _showSummary ? 1 : 0,
            child: Card(
              color: Colors.indigo.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt_long, color: Colors.indigo.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Your stay',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo.shade900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check-in: ${widget.checkIn} | Guests: ${widget.guests}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.indigo.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          ExpansionPanelList(
            animationDuration: const Duration(milliseconds: 300),
            expansionCallback: (int index, bool isExpanded) {
              setState(() => _rooms[index].isExpanded = isExpanded);
            },
            children: _rooms.map<ExpansionPanel>((RoomType room) {
              return ExpansionPanel(
                isExpanded: room.isExpanded,
                canTapOnHeader: true,
                headerBuilder: (context, isExpanded) {
                  return ListTile(
                    leading: Icon(room.icon, color: Colors.indigo),
                    title: Text(room.name),
                    subtitle: Text(
                      'RM ${room.pricePerNight} / night',
                      style: TextStyle(
                        color: Colors.indigo.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
                body: Padding(
                  padding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
                  child: Text(room.description),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
