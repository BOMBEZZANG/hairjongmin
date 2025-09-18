import 'package:flutter/material.dart';
import 'dart:math' as math;

class MindMapApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Map',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MindMapScreen(),
    );
  }
}

class MindMapScreen extends StatefulWidget {
  @override
  _MindMapScreenState createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> with TickerProviderStateMixin {
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  late MindMapData _mindMapData;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _mindMapData = MindMapData();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleNode(String nodeId) {
    setState(() {
      _mindMapData.toggleNode(nodeId);
    });
    _animationController.forward(from: 0);
  }

  bool _isPointInNode(Offset point, MindMapNode node) {
    final nodeRect = Rect.fromCenter(
      center: node.position,
      width: node.width,
      height: node.height,
    );
    return nodeRect.contains(point);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('마인드맵'),
        backgroundColor: Colors.blue[600],
        actions: [
          IconButton(
            icon: Icon(Icons.zoom_in),
            onPressed: () {
              setState(() {
                _scale = (_scale * 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.zoom_out),
            onPressed: () {
              setState(() {
                _scale = (_scale / 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.center_focus_strong),
            onPressed: () {
              setState(() {
                _scale = 1.0;
                _offset = Offset.zero;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_more),
            onPressed: () {
              setState(() {
                _mindMapData.expandAll();
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_less),
            onPressed: () {
              setState(() {
                _mindMapData.collapseAll();
              });
            },
          ),
        ],
      ),
      body: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _offset += details.delta;
          });
        },
        onTapUp: (details) {
          final adjustedPosition = Offset(
            (details.localPosition.dx - _offset.dx) / _scale,
            (details.localPosition.dy - _offset.dy) / _scale,
          );
          
          for (final node in _mindMapData.getVisibleNodes()) {
            if (_isPointInNode(adjustedPosition, node)) {
              if (node.children.isNotEmpty && node.isExpandable) {
                _toggleNode(node.id);
              }
              break;
            }
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.grey[50],
          child: Transform(
            transform: Matrix4.identity()
              ..translate(_offset.dx, _offset.dy)
              ..scale(_scale),
            child: CustomPaint(
              painter: MindMapPainter(
                mindMapData: _mindMapData,
                onNodeTap: _toggleNode,
                animation: _animationController,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class MindMapNode {
  final String id;
  final String text;
  final Color color;
  final Offset position;
  final List<MindMapNode> children;
  final double width;
  final double height;
  bool isExpanded;
  final bool isExpandable;

  MindMapNode({
    required this.id,
    required this.text,
    required this.color,
    required this.position,
    this.children = const [],
    this.width = 120,
    this.height = 40,
    this.isExpanded = true,
    this.isExpandable = true,
  });
}

class MindMapData {
  late Map<String, MindMapNode> _nodes;
  late MindMapNode _rootNode;

  MindMapData() {
    _initializeNodes();
  }

  Map<String, MindMapNode> get nodes => _nodes;
  MindMapNode get rootNode => _rootNode;

  void toggleNode(String nodeId) {
    if (_nodes.containsKey(nodeId) && _nodes[nodeId]!.isExpandable) {
      _nodes[nodeId]!.isExpanded = !_nodes[nodeId]!.isExpanded;
    }
  }

  void expandAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable) {
        node.isExpanded = true;
      }
    });
  }

  void collapseAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable && node.id != 'root') {
        node.isExpanded = false;
      }
    });
  }

  List<MindMapNode> getVisibleNodes() {
    List<MindMapNode> visibleNodes = [_rootNode];
    _addVisibleChildren(_rootNode, visibleNodes);
    return visibleNodes;
  }

  void _addVisibleChildren(MindMapNode parent, List<MindMapNode> visibleNodes) {
    if (parent.isExpanded) {
      for (final child in parent.children) {
        visibleNodes.add(child);
        _addVisibleChildren(child, visibleNodes);
      }
    }
  }

  void _initializeNodes() {
    _nodes = {};
    

    final unnamed_node_3639_4 = MindMapNode(
      id: 'unnamed_node_3639_4',
      text: '퍼머넌트 웨이브',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3639_4'] = unnamed_node_3639_4;

    final unnamed_node_1311_5 = MindMapNode(
      id: 'unnamed_node_1311_5',
      text: '염색',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1311_5'] = unnamed_node_1311_5;

    final unnamed_node_3796_6 = MindMapNode(
      id: 'unnamed_node_3796_6',
      text: '커트',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3796_6'] = unnamed_node_3796_6;

    final unnamed_node_4298_7 = MindMapNode(
      id: 'unnamed_node_4298_7',
      text: '샴푸 및 린스',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4298_7'] = unnamed_node_4298_7;

    final unnamed_node_8418_8 = MindMapNode(
      id: 'unnamed_node_8418_8',
      text: '헤어 세팅',
      color: Colors.red[500]!,
      position: Offset(1050.0, 522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8418_8'] = unnamed_node_8418_8;

    final unnamed_node_6329_3 = MindMapNode(
      id: 'unnamed_node_6329_3',
      text: '헤어 시술 기술',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 247.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3639_4, unnamed_node_1311_5, unnamed_node_3796_6, unnamed_node_4298_7, unnamed_node_8418_8],
      isExpandable: true,
    );
    _nodes['unnamed_node_6329_3'] = unnamed_node_6329_3;

    final unnamed_node_8321_10 = MindMapNode(
      id: 'unnamed_node_8321_10',
      text: '한국 미용사',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 637.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8321_10'] = unnamed_node_8321_10;

    final unnamed_node_9256_11 = MindMapNode(
      id: 'unnamed_node_9256_11',
      text: '세계 미용사',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 692.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9256_11'] = unnamed_node_9256_11;

    final unnamed_node_6224_12 = MindMapNode(
      id: 'unnamed_node_6224_12',
      text: '미용의 개념',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 747.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6224_12'] = unnamed_node_6224_12;

    final unnamed_node_9891_9 = MindMapNode(
      id: 'unnamed_node_9891_9',
      text: '미용 역사 및 개요',
      color: Colors.pink[400]!,
      position: Offset(700.0, 582.5),
      width: 105.0,
      height: 45.0,
      children: [unnamed_node_8321_10, unnamed_node_9256_11, unnamed_node_6224_12],
      isExpandable: true,
    );
    _nodes['unnamed_node_9891_9'] = unnamed_node_9891_9;

    final unnamed_node_2393_14 = MindMapNode(
      id: 'unnamed_node_2393_14',
      text: '메이크업 기술',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 862.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2393_14'] = unnamed_node_2393_14;

    final unnamed_node_4514_15 = MindMapNode(
      id: 'unnamed_node_4514_15',
      text: '네일 관리',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 917.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4514_15'] = unnamed_node_4514_15;

    final unnamed_node_8949_13 = MindMapNode(
      id: 'unnamed_node_8949_13',
      text: '메이크업 및 네일',
      color: Colors.blue[400]!,
      position: Offset(700.0, 807.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2393_14, unnamed_node_4514_15],
      isExpandable: true,
    );
    _nodes['unnamed_node_8949_13'] = unnamed_node_8949_13;

    final unnamed_node_4096_17 = MindMapNode(
      id: 'unnamed_node_4096_17',
      text: '모발 특성',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 1032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4096_17'] = unnamed_node_4096_17;

    final unnamed_node_300_18 = MindMapNode(
      id: 'unnamed_node_300_18',
      text: '두피 관리',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 1087.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_300_18'] = unnamed_node_300_18;

    final unnamed_node_7550_16 = MindMapNode(
      id: 'unnamed_node_7550_16',
      text: '모발 및 두피',
      color: Colors.grey[400]!,
      position: Offset(700.0, 977.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4096_17, unnamed_node_300_18],
      isExpandable: true,
    );
    _nodes['unnamed_node_7550_16'] = unnamed_node_7550_16;

    final unnamed_node_5632_2 = MindMapNode(
      id: 'unnamed_node_5632_2',
      text: '미용이론',
      color: Colors.purple[300]!,
      position: Offset(400.0, 187.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6329_3, unnamed_node_9891_9, unnamed_node_8949_13, unnamed_node_7550_16],
      isExpandable: true,
    );
    _nodes['unnamed_node_5632_2'] = unnamed_node_5632_2;

    final unnamed_node_7057_21 = MindMapNode(
      id: 'unnamed_node_7057_21',
      text: '전염병',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 1267.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7057_21'] = unnamed_node_7057_21;

    final unnamed_node_5346_22 = MindMapNode(
      id: 'unnamed_node_5346_22',
      text: '식중독',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 1322.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5346_22'] = unnamed_node_5346_22;

    final unnamed_node_4848_23 = MindMapNode(
      id: 'unnamed_node_4848_23',
      text: '기생충 감염',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 1377.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4848_23'] = unnamed_node_4848_23;

    final unnamed_node_8397_24 = MindMapNode(
      id: 'unnamed_node_8397_24',
      text: '직업병',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 1432.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8397_24'] = unnamed_node_8397_24;

    final unnamed_node_2333_20 = MindMapNode(
      id: 'unnamed_node_2333_20',
      text: '질병과 감염',
      color: Colors.orange[400]!,
      position: Offset(700.0, 1212.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7057_21, unnamed_node_5346_22, unnamed_node_4848_23, unnamed_node_8397_24],
      isExpandable: true,
    );
    _nodes['unnamed_node_2333_20'] = unnamed_node_2333_20;

    final unnamed_node_5861_26 = MindMapNode(
      id: 'unnamed_node_5861_26',
      text: '수질 관리',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 1547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5861_26'] = unnamed_node_5861_26;

    final unnamed_node_4708_27 = MindMapNode(
      id: 'unnamed_node_4708_27',
      text: '대기 오염',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 1602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4708_27'] = unnamed_node_4708_27;

    final unnamed_node_2978_28 = MindMapNode(
      id: 'unnamed_node_2978_28',
      text: '실내 환경',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 1657.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2978_28'] = unnamed_node_2978_28;

    final unnamed_node_3730_25 = MindMapNode(
      id: 'unnamed_node_3730_25',
      text: '환경 보건',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 1492.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5861_26, unnamed_node_4708_27, unnamed_node_2978_28],
      isExpandable: true,
    );
    _nodes['unnamed_node_3730_25'] = unnamed_node_3730_25;

    final unnamed_node_2079_30 = MindMapNode(
      id: 'unnamed_node_2079_30',
      text: '보건 사업',
      color: Colors.red[500]!,
      position: Offset(1050.0, 1772.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2079_30'] = unnamed_node_2079_30;

    final unnamed_node_15_31 = MindMapNode(
      id: 'unnamed_node_15_31',
      text: '인구 통계',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 1827.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_15_31'] = unnamed_node_15_31;

    final unnamed_node_1481_32 = MindMapNode(
      id: 'unnamed_node_1481_32',
      text: '가족 계획',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 1882.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1481_32'] = unnamed_node_1481_32;

    final unnamed_node_7593_29 = MindMapNode(
      id: 'unnamed_node_7593_29',
      text: '보건 행정',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 1717.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2079_30, unnamed_node_15_31, unnamed_node_1481_32],
      isExpandable: true,
    );
    _nodes['unnamed_node_7593_29'] = unnamed_node_7593_29;

    final unnamed_node_7764_19 = MindMapNode(
      id: 'unnamed_node_7764_19',
      text: '공중보건학',
      color: Colors.green[300]!,
      position: Offset(400.0, 1152.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2333_20, unnamed_node_3730_25, unnamed_node_7593_29],
      isExpandable: true,
    );
    _nodes['unnamed_node_7764_19'] = unnamed_node_7764_19;

    final unnamed_node_4148_35 = MindMapNode(
      id: 'unnamed_node_4148_35',
      text: '소독 정의',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 2062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4148_35'] = unnamed_node_4148_35;

    final unnamed_node_7017_36 = MindMapNode(
      id: 'unnamed_node_7017_36',
      text: '멸균 개념',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 2117.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7017_36'] = unnamed_node_7017_36;

    final unnamed_node_1948_37 = MindMapNode(
      id: 'unnamed_node_1948_37',
      text: '방부 개념',
      color: Colors.green[500]!,
      position: Offset(1050.0, 2172.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1948_37'] = unnamed_node_1948_37;

    final unnamed_node_3039_34 = MindMapNode(
      id: 'unnamed_node_3039_34',
      text: '소독 개념',
      color: Colors.blue[400]!,
      position: Offset(700.0, 2007.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4148_35, unnamed_node_7017_36, unnamed_node_1948_37],
      isExpandable: true,
    );
    _nodes['unnamed_node_3039_34'] = unnamed_node_3039_34;

    final unnamed_node_4366_39 = MindMapNode(
      id: 'unnamed_node_4366_39',
      text: '물리적 소독',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 2287.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4366_39'] = unnamed_node_4366_39;

    final unnamed_node_4115_40 = MindMapNode(
      id: 'unnamed_node_4115_40',
      text: '화학적 소독',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 2342.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4115_40'] = unnamed_node_4115_40;

    final unnamed_node_1084_38 = MindMapNode(
      id: 'unnamed_node_1084_38',
      text: '소독 방법',
      color: Colors.green[400]!,
      position: Offset(700.0, 2232.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4366_39, unnamed_node_4115_40],
      isExpandable: true,
    );
    _nodes['unnamed_node_1084_38'] = unnamed_node_1084_38;

    final unnamed_node_4078_42 = MindMapNode(
      id: 'unnamed_node_4078_42',
      text: '소독 대상',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 2457.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4078_42'] = unnamed_node_4078_42;

    final unnamed_node_8153_43 = MindMapNode(
      id: 'unnamed_node_8153_43',
      text: '소독 효과 측정',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 2512.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8153_43'] = unnamed_node_8153_43;

    final unnamed_node_3501_41 = MindMapNode(
      id: 'unnamed_node_3501_41',
      text: '소독 실무',
      color: Colors.orange[400]!,
      position: Offset(700.0, 2402.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4078_42, unnamed_node_8153_43],
      isExpandable: true,
    );
    _nodes['unnamed_node_3501_41'] = unnamed_node_3501_41;

    final unnamed_node_2008_45 = MindMapNode(
      id: 'unnamed_node_2008_45',
      text: '세균',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 2627.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2008_45'] = unnamed_node_2008_45;

    final unnamed_node_3295_46 = MindMapNode(
      id: 'unnamed_node_3295_46',
      text: '바이러스',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 2682.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3295_46'] = unnamed_node_3295_46;

    final unnamed_node_31_44 = MindMapNode(
      id: 'unnamed_node_31_44',
      text: '미생물 특성',
      color: Colors.teal[400]!,
      position: Offset(700.0, 2572.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2008_45, unnamed_node_3295_46],
      isExpandable: true,
    );
    _nodes['unnamed_node_31_44'] = unnamed_node_31_44;

    final unnamed_node_5574_33 = MindMapNode(
      id: 'unnamed_node_5574_33',
      text: '소독학',
      color: Colors.red[300]!,
      position: Offset(400.0, 1947.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3039_34, unnamed_node_1084_38, unnamed_node_3501_41, unnamed_node_31_44],
      isExpandable: true,
    );
    _nodes['unnamed_node_5574_33'] = unnamed_node_5574_33;

    final unnamed_node_4776_49 = MindMapNode(
      id: 'unnamed_node_4776_49',
      text: '피부 층',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 2862.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4776_49'] = unnamed_node_4776_49;

    final unnamed_node_1914_50 = MindMapNode(
      id: 'unnamed_node_1914_50',
      text: '표피 구성',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 2917.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1914_50'] = unnamed_node_1914_50;

    final unnamed_node_7011_51 = MindMapNode(
      id: 'unnamed_node_7011_51',
      text: '진피 구성',
      color: Colors.red[500]!,
      position: Offset(1050.0, 2972.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7011_51'] = unnamed_node_7011_51;

    final unnamed_node_9929_52 = MindMapNode(
      id: 'unnamed_node_9929_52',
      text: '피부 부속기관',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 3027.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9929_52'] = unnamed_node_9929_52;

    final unnamed_node_8594_48 = MindMapNode(
      id: 'unnamed_node_8594_48',
      text: '피부 구조',
      color: Colors.amber[400]!,
      position: Offset(700.0, 2807.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4776_49, unnamed_node_1914_50, unnamed_node_7011_51, unnamed_node_9929_52],
      isExpandable: true,
    );
    _nodes['unnamed_node_8594_48'] = unnamed_node_8594_48;

    final unnamed_node_206_54 = MindMapNode(
      id: 'unnamed_node_206_54',
      text: '피부 기능',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 3142.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_206_54'] = unnamed_node_206_54;

    final unnamed_node_3983_55 = MindMapNode(
      id: 'unnamed_node_3983_55',
      text: '피부 타입',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 3197.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3983_55'] = unnamed_node_3983_55;

    final ph_56 = MindMapNode(
      id: 'ph_56',
      text: 'pH 밸런스',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 3252.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['ph_56'] = ph_56;

    final unnamed_node_2349_53 = MindMapNode(
      id: 'unnamed_node_2349_53',
      text: '피부 생리',
      color: Colors.red[400]!,
      position: Offset(700.0, 3087.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_206_54, unnamed_node_3983_55, ph_56],
      isExpandable: true,
    );
    _nodes['unnamed_node_2349_53'] = unnamed_node_2349_53;

    final unnamed_node_8177_58 = MindMapNode(
      id: 'unnamed_node_8177_58',
      text: '염증성',
      color: Colors.green[500]!,
      position: Offset(1050.0, 3367.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8177_58'] = unnamed_node_8177_58;

    final unnamed_node_9639_59 = MindMapNode(
      id: 'unnamed_node_9639_59',
      text: '색소성',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3422.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9639_59'] = unnamed_node_9639_59;

    final unnamed_node_5543_60 = MindMapNode(
      id: 'unnamed_node_5543_60',
      text: '감염성',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3477.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5543_60'] = unnamed_node_5543_60;

    final unnamed_node_5598_61 = MindMapNode(
      id: 'unnamed_node_5598_61',
      text: '기타',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 3532.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5598_61'] = unnamed_node_5598_61;

    final unnamed_node_6249_57 = MindMapNode(
      id: 'unnamed_node_6249_57',
      text: '피부 질환',
      color: Colors.brown[400]!,
      position: Offset(700.0, 3312.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8177_58, unnamed_node_9639_59, unnamed_node_5543_60, unnamed_node_5598_61],
      isExpandable: true,
    );
    _nodes['unnamed_node_6249_57'] = unnamed_node_6249_57;

    final unnamed_node_324_63 = MindMapNode(
      id: 'unnamed_node_324_63',
      text: '화장품',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 3647.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_324_63'] = unnamed_node_324_63;

    final unnamed_node_9164_64 = MindMapNode(
      id: 'unnamed_node_9164_64',
      text: '미용기기',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 3702.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9164_64'] = unnamed_node_9164_64;

    final unnamed_node_6174_65 = MindMapNode(
      id: 'unnamed_node_6174_65',
      text: '영양',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3757.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6174_65'] = unnamed_node_6174_65;

    final unnamed_node_1942_66 = MindMapNode(
      id: 'unnamed_node_1942_66',
      text: '자외선 영향',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3812.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1942_66'] = unnamed_node_1942_66;

    final unnamed_node_504_62 = MindMapNode(
      id: 'unnamed_node_504_62',
      text: '피부 관리',
      color: Colors.orange[400]!,
      position: Offset(700.0, 3592.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_324_63, unnamed_node_9164_64, unnamed_node_6174_65, unnamed_node_1942_66],
      isExpandable: true,
    );
    _nodes['unnamed_node_504_62'] = unnamed_node_504_62;

    final unnamed_node_6822_47 = MindMapNode(
      id: 'unnamed_node_6822_47',
      text: '피부학',
      color: Colors.indigo[300]!,
      position: Offset(400.0, 2747.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8594_48, unnamed_node_2349_53, unnamed_node_6249_57, unnamed_node_504_62],
      isExpandable: true,
    );
    _nodes['unnamed_node_6822_47'] = unnamed_node_6822_47;

    final unnamed_node_6010_69 = MindMapNode(
      id: 'unnamed_node_6010_69',
      text: '공중위생관리법',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 3992.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6010_69'] = unnamed_node_6010_69;

    final unnamed_node_9251_70 = MindMapNode(
      id: 'unnamed_node_9251_70',
      text: '관련 법령',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 4047.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9251_70'] = unnamed_node_9251_70;

    final unnamed_node_8026_68 = MindMapNode(
      id: 'unnamed_node_8026_68',
      text: '법규 이해',
      color: Colors.amber[400]!,
      position: Offset(700.0, 3937.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6010_69, unnamed_node_9251_70],
      isExpandable: true,
    );
    _nodes['unnamed_node_8026_68'] = unnamed_node_8026_68;

    final unnamed_node_9118_72 = MindMapNode(
      id: 'unnamed_node_9118_72',
      text: '면허',
      color: Colors.red[500]!,
      position: Offset(1050.0, 4162.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9118_72'] = unnamed_node_9118_72;

    final unnamed_node_3380_73 = MindMapNode(
      id: 'unnamed_node_3380_73',
      text: '영업소',
      color: Colors.red[500]!,
      position: Offset(1050.0, 4217.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3380_73'] = unnamed_node_3380_73;

    final unnamed_node_1370_74 = MindMapNode(
      id: 'unnamed_node_1370_74',
      text: '업무 범위',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 4272.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1370_74'] = unnamed_node_1370_74;

    final unnamed_node_431_71 = MindMapNode(
      id: 'unnamed_node_431_71',
      text: '면허 및 영업',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 4107.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9118_72, unnamed_node_3380_73, unnamed_node_1370_74],
      isExpandable: true,
    );
    _nodes['unnamed_node_431_71'] = unnamed_node_431_71;

    final unnamed_node_2762_76 = MindMapNode(
      id: 'unnamed_node_2762_76',
      text: '위생 교육',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 4387.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2762_76'] = unnamed_node_2762_76;

    final unnamed_node_1881_77 = MindMapNode(
      id: 'unnamed_node_1881_77',
      text: '위생 기준',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4442.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1881_77'] = unnamed_node_1881_77;

    final unnamed_node_5327_78 = MindMapNode(
      id: 'unnamed_node_5327_78',
      text: '위생 평가',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4497.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5327_78'] = unnamed_node_5327_78;

    final unnamed_node_3107_79 = MindMapNode(
      id: 'unnamed_node_3107_79',
      text: '공중위생감시원',
      color: Colors.green[500]!,
      position: Offset(1050.0, 4552.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3107_79'] = unnamed_node_3107_79;

    final unnamed_node_5709_75 = MindMapNode(
      id: 'unnamed_node_5709_75',
      text: '위생 관리',
      color: Colors.blue[400]!,
      position: Offset(700.0, 4332.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2762_76, unnamed_node_1881_77, unnamed_node_5327_78, unnamed_node_3107_79],
      isExpandable: true,
    );
    _nodes['unnamed_node_5709_75'] = unnamed_node_5709_75;

    final unnamed_node_7013_81 = MindMapNode(
      id: 'unnamed_node_7013_81',
      text: '벌칙',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 4667.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7013_81'] = unnamed_node_7013_81;

    final unnamed_node_8824_82 = MindMapNode(
      id: 'unnamed_node_8824_82',
      text: '과징금',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 4722.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8824_82'] = unnamed_node_8824_82;

    final unnamed_node_7660_83 = MindMapNode(
      id: 'unnamed_node_7660_83',
      text: '청문',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 4777.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7660_83'] = unnamed_node_7660_83;

    final unnamed_node_6180_80 = MindMapNode(
      id: 'unnamed_node_6180_80',
      text: '행정 처분',
      color: Colors.grey[400]!,
      position: Offset(700.0, 4612.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7013_81, unnamed_node_8824_82, unnamed_node_7660_83],
      isExpandable: true,
    );
    _nodes['unnamed_node_6180_80'] = unnamed_node_6180_80;

    final unnamed_node_430_67 = MindMapNode(
      id: 'unnamed_node_430_67',
      text: '공중위생법규',
      color: Colors.teal[300]!,
      position: Offset(400.0, 3877.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8026_68, unnamed_node_431_71, unnamed_node_5709_75, unnamed_node_6180_80],
      isExpandable: true,
    );
    _nodes['unnamed_node_430_67'] = unnamed_node_430_67;

    final unnamed_node_4360_1 = MindMapNode(
      id: 'unnamed_node_4360_1',
      text: '미용사(일반)',
      color: Colors.orange[200]!,
      position: Offset(150.0, 122.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5632_2, unnamed_node_7764_19, unnamed_node_5574_33, unnamed_node_6822_47, unnamed_node_430_67],
      isExpandable: true,
    );
    _nodes['unnamed_node_4360_1'] = unnamed_node_4360_1;
    _rootNode = _nodes['unnamed_node_4360_1']!;
  }
}

class MindMapPainter extends CustomPainter {
  final MindMapData mindMapData;
  final Function(String) onNodeTap;
  final Animation<double> animation;

  MindMapPainter({
    required this.mindMapData,
    required this.onNodeTap,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final visibleNodes = mindMapData.getVisibleNodes();

    // 연결선 그리기
    _drawConnections(canvas, paint, visibleNodes);
    
    // 노드 그리기
    _drawNodes(canvas, textPainter, visibleNodes, size);
  }

  void _drawConnections(Canvas canvas, Paint paint, List<MindMapNode> visibleNodes) {
    paint.color = Colors.grey[400]!;
    paint.strokeWidth = 2.0;

    for (final node in visibleNodes) {
      if (node.isExpanded) {
        for (final child in node.children) {
          if (visibleNodes.contains(child)) {
            _drawCurvedLine(canvas, paint, node.position, child.position);
          }
        }
      }
    }
  }

  void _drawCurvedLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    final path = Path();
    path.moveTo(start.dx, start.dy);
    
    final controlPoint1 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      start.dy,
    );
    final controlPoint2 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      end.dy,
    );
    
    path.cubicTo(
      controlPoint1.dx, controlPoint1.dy,
      controlPoint2.dx, controlPoint2.dy,
      end.dx, end.dy,
    );
    
    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, TextPainter textPainter, List<MindMapNode> visibleNodes, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final node in visibleNodes) {
      _drawNode(canvas, textPainter, paint, node, size);
    }
  }

  void _drawNode(Canvas canvas, TextPainter textPainter, Paint paint, MindMapNode node, Size size) {
    // 노드 배경 그리기
    paint.color = node.color;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: node.position, width: node.width, height: node.height),
      Radius.circular(20),
    );
    canvas.drawRRect(rect, paint);

    // 테두리 그리기
    paint.style = PaintingStyle.stroke;
    paint.color = node.color.withOpacity(0.8);
    paint.strokeWidth = 2;
    canvas.drawRRect(rect, paint);
    paint.style = PaintingStyle.fill;

    // 확장/축소 아이콘 그리기 (하위 노드가 있는 경우)
    if (node.children.isNotEmpty && node.isExpandable) {
      _drawExpandIcon(canvas, paint, node);
    }

    // 텍스트 그리기
    textPainter.text = TextSpan(
      text: node.text,
      style: TextStyle(
        color: Colors.black87,
        fontSize: node.text.length > 8 ? 11 : 12,
        fontWeight: FontWeight.w600,
      ),
    );
    textPainter.layout(maxWidth: node.width - 10);
    
    final textOffset = Offset(
      node.position.dx - textPainter.width / 2,
      node.position.dy - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);
  }

  void _drawExpandIcon(Canvas canvas, Paint paint, MindMapNode node) {
    paint.color = Colors.white;
    paint.style = PaintingStyle.fill;
    
    final iconSize = 16.0;
    final iconCenter = Offset(
      node.position.dx + node.width / 2 - iconSize / 2,
      node.position.dy - node.height / 2 + iconSize / 2,
    );
    
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[600]!;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[700]!;
    paint.strokeWidth = 2;
    
    canvas.drawLine(
      Offset(iconCenter.dx - 4, iconCenter.dy),
      Offset(iconCenter.dx + 4, iconCenter.dy),
      paint,
    );
    
    if (!node.isExpanded) {
      canvas.drawLine(
        Offset(iconCenter.dx, iconCenter.dy - 4),
        Offset(iconCenter.dx, iconCenter.dy + 4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
