
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TaxiBooking{
    //enum that represents the states of the booking during the journey
    enum BookingStatus{
        //booking created
        Requested,
        //drivers accepts the journey
        Accepted,
        //both passenger and drivers confirm the end of the journey
        Completed,
        //payment released
        Paid
    }

    struct Booking {
    // variables for the contract
        //address for the passenger's and driver's wallet
      address passenger;
      address driver;
      // uint256 that stores an unsigned integer for the payment in wei
      uint256 fare;
      //boolean to check stated of journey before releasing payment
      bool driverCompleted;
      bool passengerConfirmed;
      //boolean to check if payments has been relased to avoid double payment
      bool paymentReleased;
      //current booking status
      BookingStatus status;
    }

    //Counts how many bookings ahve been created
    uint256 public bookingCount;

    //Connects a booking ID to its Booking information. Example: booking[1] stores booking 1 info
    mapping(uint256 => Booking) public bookings;


    //Events that create records in the transaction log when the actions happen
    event BookingCreated(
        uint256 bookingId,
        address passenger,
        uint256 fare
    );

    event BookingAccepted(uint256 bookingId, address driver);

    event JourneyCompleted(uint256 bookingId);

    event JourneyConfirmed(uint256 bookingId);

    event PaymentReleased(
        uint256 bookingId,
        address driver,
        uint256 fare
    );




        //function that can receive payment in ETH
        function bookTaxi() public payable {

        //Checks that the payment is in wei and greater than zero
        // msg.value is the amount in ETH sent with the transaction    
        require(msg.value > 0, "Fare must be higher than zero");

        //Generates the booking ID
        bookingCount++;

        //creates a new booking and stores in the mapping
        bookings[bookingCount] = Booking({
            //Wallet address calling the function
            passenger: msg.sender,
            // (0) means that there is no driver assigned yet
            driver: address(0),
            //receives the payment 
            fare: msg.value,
            //boolean set to false to represent that neither of them confirmed the end of the journey
            driverCompleted: false,
            passengerConfirmed: false,
            //boolean set to false to track when paymen was released and avoid double payment
            paymentReleased: false,
            //set the initial state of the booking status
            status: BookingStatus.Requested
        });
        //creates a record every time a booking is created
         emit BookingCreated(bookingCount, msg.sender, msg.value);
    }



    //Function allows the driver to accept an available booking
    function acceptBooking(uint256 _bookingId) public {

        //Creates a reference to the booking stored in the map,
        //"storage" means that the changes made to this variable update the current booking in the blockchain
        Booking storage booking = bookings[_bookingId];

        //Checks if the booking ID is valid
        require(_bookingId > 0 && _bookingId <= bookingCount, "The booking does not exists");

        //Only the bookings in the "Requested" state can be accepted
        require(booking.status == BookingStatus.Requested, "The booking is not available");

        //checks that the passenger cannot accept its own booking
        require(msg.sender != booking.passenger, "Only the driver can accept the booking");

        //Assigns the caller's wallet address as the driver
        booking.driver = msg.sender;

        //Changes the booking status from "Requested" to "Accepted"
        booking.status = BookingStatus.Accepted;

        //Records that the booking has been accepted
        emit BookingAccepted(_bookingId, msg.sender);

    }

    //Function allows driver to confirm the completion of the journey
    function completeJourney(uint256 _bookingId) public{

        //Cheks that booking ID exists
        require(_bookingId > 0 && _bookingId <= bookingCount, "The booking does not exist");

        //Gets the booking from the mapping
        Booking storage booking = bookings[_bookingId];

        //Checks if the callers is the driver
        require(msg.sender == booking.driver, "Only the driver can complete the journey");

        //Checks that the booking is being accepted before continue
        require(booking.status == BookingStatus.Accepted, "The booking has not been accepted");

        //Prevents that the driver completes the journey twice
        require(!booking.driverCompleted, "The driver has already completed the journey");

        //Records the driver's confirmation
        booking.driverCompleted = true;

        //Creates an event in the transaction logs when booking is marked as "completed"
        emit JourneyCompleted(_bookingId);

    }

    //Allow passenger to confirm the journey
    function confirmJourney(uint256 _bookingId) public {

        //Checks that booking ID exists
        require(_bookingId > 0 && _bookingId <= bookingCount, "The booking does not exists");

        //Gets the booking from the mapping
        Booking storage booking = bookings[_bookingId];

        //Checks that only the passenger that created the booking can confirm it
        require(msg.sender == booking.passenger, "Only the passenger can confirme the journey status");

        //The driver must have confirmed the completion of the journey first
        require(booking.driverCompleted, "The driver has not completed the journey");

        //Prevents tha the passenger confirms more than once
        require(!booking.passengerConfirmed, "The journey has already been confirmed by the passenger");

        //Records the passenger's confirmation
        booking.passengerConfirmed = true;

        //Changes the state to "Completed"
        booking.status = BookingStatus.Completed;

        //Records the passenger's confirmation in the transaction logs
        emit JourneyConfirmed(_bookingId);

        //Calls the internal function that releases the payment
        releasePayment(_bookingId);

    }

    //Funtions transfers the fare to the driver
    //"internal" means that the functions can only be called from inside the contract
    function releasePayment(uint256 _bookingId) internal {

        //Gets the booking from the mapping
        Booking storage booking = bookings[_bookingId];

        //Chat that the journey's completion it's been accepted by both sides
        require(booking.driverCompleted && booking.passengerConfirmed, "Journey needs to be confirmed by both parties");

        //Makes sure that the payment has not already been released
        require(!booking.paymentReleased, "The payment has already been released");

        //Updates the booking status before transfering the ETH
        booking.paymentReleased = true;
        booking.status = BookingStatus.Paid;

        //Sends the payment to the driver's wallet and "payable" converts the address into
        // one that can receive ETH
        (bool success,) = payable(booking.driver) .call{value: booking.fare}("");

        //Reverts the transaction if this one fails
        require(success, "Payment transfer failed");

        //Records that the payment has been released
        emit PaymentReleased(_bookingId, booking.driver, booking.fare);

    }



   
}