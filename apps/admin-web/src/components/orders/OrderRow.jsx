import React from 'react';

const OrderRow = ({ order }) => {
    return (
        <div className="order-row">
            <span>{order.id}</span>
            <span>{order.status}</span>
            <button>Accept</button>
            <button>Reject</button>
            <button>Out for Delivery</button>
            <button>Complete</button>
        </div>
    );
};

export default OrderRow;
