/****************************************************************************
** Meta object code from reading C++ file 'executionwindow.h'
**
** Created: Sat 22. Oct 21:11:14 2016
**      by: The Qt Meta Object Compiler version 63 (Qt 4.8.4)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../cuuu/executionwindow.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'executionwindow.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.4. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_ExecutionWindow[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       4,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       0,       // signalCount

 // slots: signature, parameters, type, tag, flags
      17,   16,   16,   16, 0x08,
      41,   16,   16,   16, 0x08,
      66,   16,   16,   16, 0x08,
      89,   16,   16,   16, 0x08,

       0        // eod
};

static const char qt_meta_stringdata_ExecutionWindow[] = {
    "ExecutionWindow\0\0on_nextButton_pressed()\0"
    "on_nextButton_released()\0"
    "on_endButton_pressed()\0on_endButton_released()\0"
};

void ExecutionWindow::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        ExecutionWindow *_t = static_cast<ExecutionWindow *>(_o);
        switch (_id) {
        case 0: _t->on_nextButton_pressed(); break;
        case 1: _t->on_nextButton_released(); break;
        case 2: _t->on_endButton_pressed(); break;
        case 3: _t->on_endButton_released(); break;
        default: ;
        }
    }
    Q_UNUSED(_a);
}

const QMetaObjectExtraData ExecutionWindow::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject ExecutionWindow::staticMetaObject = {
    { &QDialog::staticMetaObject, qt_meta_stringdata_ExecutionWindow,
      qt_meta_data_ExecutionWindow, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &ExecutionWindow::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *ExecutionWindow::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *ExecutionWindow::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_ExecutionWindow))
        return static_cast<void*>(const_cast< ExecutionWindow*>(this));
    return QDialog::qt_metacast(_clname);
}

int ExecutionWindow::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QDialog::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 4)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 4;
    }
    return _id;
}
QT_END_MOC_NAMESPACE
