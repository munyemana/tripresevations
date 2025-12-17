import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';
import 'reservation_confirmation_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final int tripId;
  final Map<String, dynamic> tripDetails;

  const SeatSelectionScreen({
    super.key,
    required this.tripId,
    required this.tripDetails,
  });

  @override
  _SeatSelectionScreenState createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final ClientProvider _clientProvider = ClientProvider();
  List<dynamic> _seats = [];
  int? _selectedSeatId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSeats();
  }

  Future<void> _loadSeats() async {
    setState(() => _isLoading = true);

    try {
      final result = await _clientProvider.getTripSeats(widget.tripId);

      if (result['success']) {
        setState(() {
          _seats = result['seats'];
          _isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'])),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _selectSeat(int seatId) {
    setState(() {
      _selectedSeatId = seatId;
    });
  }

  void _confirmSelection() {
    if (_selectedSeatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un siège')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationConfirmationScreen(
          tripId: widget.tripId,
          seatId: _selectedSeatId!,
          tripDetails: widget.tripDetails,
          selectedSeat: _seats.firstWhere((seat) => seat['id'] == _selectedSeatId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.tripDetails;
    final price = trip['price'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sélection du siège'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sélectionnez votre siège',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'Bus ${trip['bus_number']} - ${trip['capacity']} places',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$price FBU',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Légende
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  color: Colors.green,
                  label: 'Disponible',
                ),
                const SizedBox(width: 16),
                _buildLegendItem(
                  color: Colors.grey,
                  label: 'Occupé',
                ),
                const SizedBox(width: 16),
                _buildLegendItem(
                  color: Colors.blue,
                  label: 'Sélectionné',
                ),
              ],
            ),
          ),

          // Plan du bus
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildBusLayout(),
            ),
          ),

          // Bouton de confirmation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Column(
              children: [
                if (_selectedSeatId != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Siège sélectionné:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        _seats.firstWhere((seat) => seat['id'] == _selectedSeatId)['seat_number'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedSeatId != null ? _confirmSelection : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedSeatId != null ? Colors.blue : Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Confirmer la sélection',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[300]!),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildBusLayout() {
    // Organiser les sièges en rangées (ex: 2x2)
    int seatsPerRow = 4;
    int totalRows = (_seats.length / seatsPerRow).ceil();

    // Séparer les sièges par rangées
    List<List<dynamic>> rows = [];
    for (int i = 0; i < totalRows; i++) {
      int start = i * seatsPerRow;
      int end = (i + 1) * seatsPerRow;
      if (end > _seats.length) end = _seats.length;
      rows.add(_seats.sublist(start, end));
    }

    return Column(
      children: [
        // Plaque avant du bus
        Container(
          width: 200,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[800],
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Text(
              'AVANT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Allée centrale
        Container(
          height: 40,
          width: 80,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(
            child: Text(
              'Allée',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Sièges
        Column(
          children: rows.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final rowSeats = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Numéro de rangée
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      '${rowIndex + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  // Sièges de gauche (2)
                  Row(
                    children: rowSeats.sublist(0, rowSeats.length > 2 ? 2 : rowSeats.length).map((seat) {
                      return _buildSeatWidget(seat);
                    }).toList(),
                  ),

                  // Espace pour l'allée
                  const SizedBox(width: 60),

                  // Sièges de droite (2)
                  if (rowSeats.length > 2)
                    Row(
                      children: rowSeats.sublist(2).map((seat) {
                        return _buildSeatWidget(seat);
                      }).toList(),
                    ),
                ],
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 40),

        // Plaque arrière du bus
        Container(
          width: 200,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[800],
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Text(
              'ARRIÈRE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeatWidget(Map<String, dynamic> seat) {
    final isAvailable = seat['is_available'] == 1;
    final isSelected = _selectedSeatId == seat['id'];
    final seatNumber = seat['seat_number'];

    Color seatColor = Colors.grey;
    if (isSelected) {
      seatColor = Colors.blue;
    } else if (isAvailable) {
      seatColor = Colors.green;
    }

    return GestureDetector(
      onTap: isAvailable ? () => _selectSeat(seat['id']) : null,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.blue[800]! : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Center(
          child: Text(
            seatNumber,
            style: TextStyle(
              color: isAvailable ? Colors.white : Colors.grey[200],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}