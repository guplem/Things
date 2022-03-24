import 'package:flutter/material.dart';
import 'package:time_manager/widgets/card_custom.dart';

class TextFormFieldCustom extends StatelessWidget {
  const TextFormFieldCustom({
    Key? key,
    required TextEditingController nameController,
  })  : _nameController = nameController,
        super(key: key);

  final TextEditingController _nameController;

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: Padding(
        padding: EdgeInsets.only(top: _nameController.text.isNotEmpty ? 18 : 0),
        child: TextFormField(
          controller: _nameController,
          style: Theme.of(context).textTheme.bodyText1,
          decoration: InputDecoration(
            filled: true,
            labelText: 'Name',
            fillColor: Colors.transparent,
            floatingLabelStyle: Theme.of(context).textTheme.headline5!.copyWith(fontSize: Theme.of(context).textTheme.headline5!.fontSize! * 1.35),
            labelStyle: Theme.of(context).textTheme.headline5,
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
            border: const OutlineInputBorder(borderSide: BorderSide.none /*tansparent border*/),
          ),
          maxLines: null,
        ),
      ),
      //padding: const EdgeInsets.only(left: 13, right: 13, top: 20),
    );
  }
}
