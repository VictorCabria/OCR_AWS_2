class ExtractedFields {
  final String? nombre;
  final String? apellido;
  final String? numeroDocumento;
  final String? fechaNacimiento;
  final String? direccion;
  final String? telefono;
  final String? email;
  final String? tipoDocumento;
  final String? fechaExpedicion;
  final String? lugarExpedicion;
  final String? numeroPasaporte;
  final String? nacionalidad;
  final String? profesion;
  final String? estadoCivil;
  final String? genero;
  final String? rh;
  final String? fechaVencimiento;
  final String? codigoBarras;
  final String? firma;
  final String? foto;
  final String? huellaDactilar;
  final String? observaciones;
  
  // Nuevos campos del backend
  final List<String>? fechas;
  final List<String>? montos;
  final List<String>? numeros;
  final List<String>? porcentajes;
  final List<String>? codigoPostal;
  final String? empresa;
  final String? cargo;
  final List<String>? referencia;
  final List<String>? urls;
  final String? idioma;
  final List<String>? telefonosAdicionales;
  final List<String>? emailsAdicionales;
  
  // Valores monetarios específicos
  final List<String>? total;
  final List<String>? subtotal;
  final List<String>? iva;
  
  final double confidence;
  final DateTime extractedAt;

  ExtractedFields({
    this.nombre,
    this.apellido,
    this.numeroDocumento,
    this.fechaNacimiento,
    this.direccion,
    this.telefono,
    this.email,
    this.tipoDocumento,
    this.fechaExpedicion,
    this.lugarExpedicion,
    this.numeroPasaporte,
    this.nacionalidad,
    this.profesion,
    this.estadoCivil,
    this.genero,
    this.rh,
    this.fechaVencimiento,
    this.codigoBarras,
    this.firma,
    this.foto,
    this.huellaDactilar,
    this.observaciones,
    this.fechas,
    this.montos,
    this.numeros,
    this.porcentajes,
    this.codigoPostal,
    this.empresa,
    this.cargo,
    this.referencia,
    this.urls,
    this.idioma,
    this.telefonosAdicionales,
    this.emailsAdicionales,
    this.total,
    this.subtotal,
    this.iva,
    required this.confidence,
    required this.extractedAt,
  });

  factory ExtractedFields.fromJson(Map<String, dynamic> json) {
    return ExtractedFields(
      nombre: json['nombre'],
      apellido: json['apellido'],
      numeroDocumento: json['numeroDocumento'],
      fechaNacimiento: json['fechaNacimiento'],
      direccion: json['direccion'],
      telefono: json['telefono'],
      email: json['email'],
      tipoDocumento: json['tipoDocumento'],
      fechaExpedicion: json['fechaExpedicion'],
      lugarExpedicion: json['lugarExpedicion'],
      numeroPasaporte: json['numeroPasaporte'],
      nacionalidad: json['nacionalidad'],
      profesion: json['profesion'],
      estadoCivil: json['estadoCivil'],
      genero: json['genero'],
      rh: json['rh'],
      fechaVencimiento: json['fechaVencimiento'],
      codigoBarras: json['codigoBarras'],
      firma: json['firma'],
      foto: json['foto'],
      huellaDactilar: json['huellaDactilar'],
      observaciones: json['observaciones'],
      confidence: json['confidence']?.toDouble() ?? 0.0,
      extractedAt: DateTime.parse(json['extractedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'numeroDocumento': numeroDocumento,
      'fechaNacimiento': fechaNacimiento,
      'direccion': direccion,
      'telefono': telefono,
      'email': email,
      'tipoDocumento': tipoDocumento,
      'fechaExpedicion': fechaExpedicion,
      'lugarExpedicion': lugarExpedicion,
      'numeroPasaporte': numeroPasaporte,
      'nacionalidad': nacionalidad,
      'profesion': profesion,
      'estadoCivil': estadoCivil,
      'genero': genero,
      'rh': rh,
      'fechaVencimiento': fechaVencimiento,
      'codigoBarras': codigoBarras,
      'firma': firma,
      'foto': foto,
      'huellaDactilar': huellaDactilar,
      'observaciones': observaciones,
      'confidence': confidence,
      'extractedAt': extractedAt.toIso8601String(),
    };
  }

  List<FieldItem> getFieldItems() {
    List<FieldItem> items = [];
    
    if (nombre != null) items.add(FieldItem('Nombre', nombre!, confidence));
    if (apellido != null) items.add(FieldItem('Apellido', apellido!, confidence));
    if (numeroDocumento != null) items.add(FieldItem('Número de Documento', numeroDocumento!, confidence));
    if (fechaNacimiento != null) items.add(FieldItem('Fecha de Nacimiento', fechaNacimiento!, confidence));
    if (direccion != null) items.add(FieldItem('Dirección', direccion!, confidence));
    if (telefono != null) items.add(FieldItem('Teléfono', telefono!, confidence));
    if (email != null) items.add(FieldItem('Email', email!, confidence));
    if (tipoDocumento != null) items.add(FieldItem('Tipo de Documento', tipoDocumento!, confidence));
    if (fechaExpedicion != null) items.add(FieldItem('Fecha de Expedición', fechaExpedicion!, confidence));
    if (lugarExpedicion != null) items.add(FieldItem('Lugar de Expedición', lugarExpedicion!, confidence));
    if (numeroPasaporte != null) items.add(FieldItem('Número de Pasaporte', numeroPasaporte!, confidence));
    if (nacionalidad != null) items.add(FieldItem('Nacionalidad', nacionalidad!, confidence));
    if (profesion != null) items.add(FieldItem('Profesión', profesion!, confidence));
    if (estadoCivil != null) items.add(FieldItem('Estado Civil', estadoCivil!, confidence));
    if (genero != null) items.add(FieldItem('Género', genero!, confidence));
    if (rh != null) items.add(FieldItem('RH', rh!, confidence));
    if (fechaVencimiento != null) items.add(FieldItem('Fecha de Vencimiento', fechaVencimiento!, confidence));
    if (codigoBarras != null) items.add(FieldItem('Código de Barras', codigoBarras!, confidence));
    if (firma != null) items.add(FieldItem('Firma', firma!, confidence));
    if (foto != null) items.add(FieldItem('Foto', foto!, confidence));
    if (huellaDactilar != null) items.add(FieldItem('Huella Dactilar', huellaDactilar!, confidence));
    if (observaciones != null) items.add(FieldItem('Observaciones', observaciones!, confidence));
    
    // Nuevos campos del backend
    if (fechas != null && fechas!.isNotEmpty) {
      items.add(FieldItem('Fechas Encontradas', fechas!.join(', '), confidence));
    }
    if (montos != null && montos!.isNotEmpty) {
      items.add(FieldItem('Valores Monetarios', montos!.join(', '), confidence));
    }
    if (numeros != null && numeros!.isNotEmpty) {
      items.add(FieldItem('Números Importantes', numeros!.join(', '), confidence));
    }
    if (porcentajes != null && porcentajes!.isNotEmpty) {
      items.add(FieldItem('Porcentajes', porcentajes!.join(', '), confidence));
    }
    if (codigoPostal != null && codigoPostal!.isNotEmpty) {
      items.add(FieldItem('Códigos Postales', codigoPostal!.join(', '), confidence));
    }
    if (empresa != null) items.add(FieldItem('Empresa', empresa!, confidence));
    if (cargo != null) items.add(FieldItem('Cargo/Profesión', cargo!, confidence));
    if (referencia != null && referencia!.isNotEmpty) {
      items.add(FieldItem('Referencias', referencia!.join(', '), confidence));
    }
    if (urls != null && urls!.isNotEmpty) {
      items.add(FieldItem('URLs', urls!.join(', '), confidence));
    }
    if (idioma != null) items.add(FieldItem('Idioma Detectado', idioma!, confidence));
    if (telefonosAdicionales != null && telefonosAdicionales!.isNotEmpty) {
      items.add(FieldItem('Teléfonos Adicionales', telefonosAdicionales!.join(', '), confidence));
    }
    if (emailsAdicionales != null && emailsAdicionales!.isNotEmpty) {
      items.add(FieldItem('Emails Adicionales', emailsAdicionales!.join(', '), confidence));
    }
    
    // Valores monetarios específicos
    if (total != null && total!.isNotEmpty) {
      items.add(FieldItem('Total', total!.join(', '), confidence));
    }
    if (subtotal != null && subtotal!.isNotEmpty) {
      items.add(FieldItem('Subtotal', subtotal!.join(', '), confidence));
    }
    if (iva != null && iva!.isNotEmpty) {
      items.add(FieldItem('IVA/Impuestos', iva!.join(', '), confidence));
    }
    
    return items;
  }
}

class FieldItem {
  final String label;
  final String value;
  final double confidence;

  FieldItem(this.label, this.value, this.confidence);
}
