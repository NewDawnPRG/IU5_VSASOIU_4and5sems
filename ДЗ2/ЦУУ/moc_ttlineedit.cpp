/****************************************************************************
** Meta object code from reading C++ file 'ttlineedit.h'
**
** Created: Sat 22. Oct 18:09:15 2016
**      by: The Qt Meta Object Compiler version 63 (Qt 4.8.4)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../cuuu/ttlineedit.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'ttlineedit.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.4. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_TTLineEdit[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       6,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       0,       // signalCount

 // slots: signature, parameters, type, tag, flags
      12,   11,   11,   11, 0x08,
      37,   11,   11,   11, 0x08,
      61,   11,   11,   11, 0x08,
     101,   11,   11,   11, 0x08,
     140,   11,   11,   11, 0x08,
     174,   11,   11,   11, 0x08,

       0        // eod
};

static const char qt_meta_stringdata_TTLineEdit[] = {
    "TTLineEdit\0\0onStateEditingFinished()\0"
    "onStateChanged(QString)\0"
    "onTransitionConditionsEditingFinished()\0"
    "onTransitionConditionsChanged(QString)\0"
    "onControlSignalsEditingFinished()\0"
    "onControlSignalsChanged(QString)\0"
};

void TTLineEdit::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        TTLineEdit *_t = static_cast<TTLineEdit *>(_o);
        switch (_id) {
        case 0: _t->onStateEditingFinished(); break;
        case 1: _t->onStateChanged((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 2: _t->onTransitionConditionsEditingFinished(); break;
        case 3: _t->onTransitionConditionsChanged((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 4: _t->onControlSignalsEditingFinished(); break;
        case 5: _t->onControlSignalsChanged((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData TTLineEdit::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject TTLineEdit::staticMetaObject = {
    { &QLineEdit::staticMetaObject, qt_meta_stringdata_TTLineEdit,
      qt_meta_data_TTLineEdit, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &TTLineEdit::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *TTLineEdit::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *TTLineEdit::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_TTLineEdit))
        return static_cast<void*>(const_cast< TTLineEdit*>(this));
    return QLineEdit::qt_metacast(_clname);
}

int TTLineEdit::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QLineEdit::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 6)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 6;
    }
    return _id;
}
QT_END_MOC_NAMESPACE
