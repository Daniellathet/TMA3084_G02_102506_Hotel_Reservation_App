import 'package:flutter/material.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  final RoomPreference preferred;
  final int guests;
  final String checkIn;
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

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
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(
                Icons.event_available,
                color: Color(0xFF740001),
              ),
              title: Text('Check-in ${widget.checkIn}'),
              subtitle: Text('${widget.guests} guests'),
            ),
            ExpansionPanelList(
              elevation: 2,
              materialGapSize: 12,
              dividerColor: Colors.transparent,
              expansionCallback: (index, _) {
                setState(
                  () => _rooms[index].isExpanded = !_rooms[index].isExpanded,
                );
              },
              children: [
                for (final room in _rooms)
                  ExpansionPanel(
                    backgroundColor: const Color(0xFFFFF9EA),
                    canTapOnHeader: true,
                    isExpanded: room.isExpanded,
                    headerBuilder: (_, _) => ListTile(
                      leading: Icon(room.icon, color: const Color(0xFF740001)),
                      title: Text(
                        room.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    body: Padding(
                      padding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(room.description),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
